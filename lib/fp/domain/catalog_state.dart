// ═══════════════════════════════════════════════════════════════════════════════
// FP Core: CatalogState
//
// THE SINGLE SOURCE OF TRUTH for the entire catalog feature.
//
// KEY FP PRINCIPLES DEMONSTRATED HERE:
//
// 1. IMMUTABILITY — every field is final. Nothing can be mutated in place.
//    To "change" state, you produce a NEW CatalogState via copyWith.
//    The old state is untouched — making time-travel and undo trivial.
//
// 2. DERIVED DATA, NEVER STORED TWICE — cartTotal, filteredProducts, and
//    paginatedProducts are computed getters. They cannot go out of sync
//    with their sources because they ARE their sources, recalculated on demand.
//
// 3. PURE FUNCTIONS — the filter/sort pipeline is a chain of pure functions.
//    Same inputs → always same outputs. No hidden dependencies on 'this'.
//    Each function can be tested in isolation with no widget setup.
//
// 4. UNDO FOR FREE — history is just List<CatalogState>. Every mutation pushes
//    the previous state before replacing it. Undo = pop last. No per-action
//    serialization needed. Works for EVERY operation automatically.
// ═══════════════════════════════════════════════════════════════════════════════

import 'package:equatable/equatable.dart';
import 'product.dart';

// ─── Sealed state wrapper (loading / error / data) ──────────────────────────

sealed class CatalogLoadState extends Equatable {
  const CatalogLoadState();
}

final class CatalogInitial extends CatalogLoadState {
  const CatalogInitial();
  @override
  List<Object?> get props => [];
}

final class CatalogLoading extends CatalogLoadState {
  const CatalogLoading();
  @override
  List<Object?> get props => [];
}

final class CatalogError extends CatalogLoadState {
  const CatalogError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

final class CatalogReady extends CatalogLoadState {
  const CatalogReady();
  @override
  List<Object?> get props => [];
}

// ─── The actual state record ─────────────────────────────────────────────────

const int kPageSize = 8;

class CatalogState extends Equatable {
  const CatalogState({
    this.loadState = const CatalogInitial(),
    this.allProducts = const [],
    this.pendingEdits = const {},  // local edits overlaid on allProducts
    this.searchQuery = '',
    this.selectedCategory,
    this.sortBy = SortOption.nameAsc,
    this.selectedIds = const {},
    this.isSelectionMode = false,
    this.favoriteIds = const {},
    this.cartQuantities = const {},
    this.currentPage = 1,
    this.history = const [],       // previous states — undo pops from here
  });

  final CatalogLoadState loadState;

  // ── RAW DATA (the only true sources) ────────────────────────────────────────
  final List<Product> allProducts;

  // Pending local edits: productId → edited Product.
  // The original in allProducts is NEVER touched.
  final Map<String, Product> pendingEdits;

  // ── FILTER / SEARCH / SORT INPUTS ───────────────────────────────────────────
  final String searchQuery;
  final String? selectedCategory; // null = All
  final SortOption sortBy;

  // ── SELECTION ───────────────────────────────────────────────────────────────
  final Set<String> selectedIds;
  final bool isSelectionMode;

  // ── FAVOURITES ───────────────────────────────────────────────────────────────
  final Set<String> favoriteIds;

  // ── CART ─────────────────────────────────────────────────────────────────────
  final Map<String, int> cartQuantities;

  // ── PAGINATION ───────────────────────────────────────────────────────────────
  final int currentPage;

  // ── UNDO HISTORY ─────────────────────────────────────────────────────────────
  final List<CatalogState> history;

  // ═══════════════════════════════════════════════════════════════════════════
  // DERIVED GETTERS — computed, never stored.
  //
  // These CANNOT get out of sync because they recalculate every time.
  // In the OOP version, the equivalent fields are stored separately and
  // must be manually kept in sync — a constant source of bugs.
  // ═══════════════════════════════════════════════════════════════════════════

  // Applies pending local edits as a view-layer overlay.
  List<Product> get effectiveProducts => allProducts.map((p) => pendingEdits[p.id] ?? p).toList();

  // Applies search → category filter → sort. Pure pipeline.
  List<Product> get filteredProducts {
    var result = effectiveProducts;

    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      result = result
          .where((p) =>
              p.name.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q))
          .toList();
    }

    if (selectedCategory != null) {
      result = result.where((p) => p.category == selectedCategory).toList();
    }

    return _sorted(result, sortBy);
  }

  // Applies pagination on top of filtered results.
  List<Product> get paginatedProducts =>
      filteredProducts.take(currentPage * kPageSize).toList();

  bool get hasMore => filteredProducts.length > currentPage * kPageSize;

  // Cart total derived from cartQuantities + effective prices.
  // Recomputed each time — ALWAYS reflects current (possibly locally-edited) prices.
  double get cartTotal {
    double total = 0.0;
    for (final entry in cartQuantities.entries) {
      final product = effectiveProducts.firstWhere(
        (p) => p.id == entry.key,
        orElse: () => const Product(
            id: '', name: '', category: '', price: 0, rating: 0, reviewCount: 0, description: ''),
      );
      total += product.price * entry.value;
    }
    return total;
  }

  int get totalCartItems =>
      cartQuantities.values.fold(0, (sum, qty) => sum + qty);

  int get totalFavorites => favoriteIds.length;

  bool canUndo() => history.isNotEmpty;

  // ═══════════════════════════════════════════════════════════════════════════
  // copyWith — the only way to "mutate" state.
  //
  // Returns a brand-new CatalogState. The original is NEVER changed.
  // This is what makes time-travel debugging and undo trivial.
  // ═══════════════════════════════════════════════════════════════════════════

  CatalogState copyWith({
    CatalogLoadState? loadState,
    List<Product>? allProducts,
    Map<String, Product>? pendingEdits,
    String? searchQuery,
    String? selectedCategory,
    bool clearCategory = false,
    SortOption? sortBy,
    Set<String>? selectedIds,
    bool? isSelectionMode,
    Set<String>? favoriteIds,
    Map<String, int>? cartQuantities,
    int? currentPage,
    List<CatalogState>? history,
  }) =>
      CatalogState(
        loadState: loadState ?? this.loadState,
        allProducts: allProducts ?? this.allProducts,
        pendingEdits: pendingEdits ?? this.pendingEdits,
        searchQuery: searchQuery ?? this.searchQuery,
        selectedCategory:
            clearCategory ? null : (selectedCategory ?? this.selectedCategory),
        sortBy: sortBy ?? this.sortBy,
        selectedIds: selectedIds ?? this.selectedIds,
        isSelectionMode: isSelectionMode ?? this.isSelectionMode,
        favoriteIds: favoriteIds ?? this.favoriteIds,
        cartQuantities: cartQuantities ?? this.cartQuantities,
        currentPage: currentPage ?? this.currentPage,
        history: history ?? this.history,
      );

  @override
  List<Object?> get props => [
        loadState,
        allProducts,
        pendingEdits,
        searchQuery,
        selectedCategory,
        sortBy,
        selectedIds,
        isSelectionMode,
        favoriteIds,
        cartQuantities,
        currentPage,
        history,
      ];
}

// ═══════════════════════════════════════════════════════════════════════════════
// PURE FUNCTIONS — no state captured, no side effects.
//
// These can be unit-tested with a single function call.
// Pass in a list, get back a new sorted list. Nothing else happens.
// ═══════════════════════════════════════════════════════════════════════════════

List<Product> _sorted(List<Product> products, SortOption sort) {
  final result = List<Product>.from(products);
  result.sort((a, b) => switch (sort) {
        SortOption.nameAsc => a.name.compareTo(b.name),
        SortOption.nameDsc => b.name.compareTo(a.name),
        SortOption.priceAsc => a.price.compareTo(b.price),
        SortOption.priceDsc => b.price.compareTo(a.price),
        SortOption.ratingDsc => b.rating.compareTo(a.rating),
      });
  return result;
}

// Exposed for testing:
List<Product> sortProducts(List<Product> products, SortOption sort) =>
    _sorted(products, sort);

List<Product> filterByCategory(List<Product> products, String? category) =>
    category == null ? products : products.where((p) => p.category == category).toList();

List<Product> searchProducts(List<Product> products, String query) {
  if (query.isEmpty) return products;
  final q = query.toLowerCase();
  return products
      .where((p) =>
          p.name.toLowerCase().contains(q) || p.description.toLowerCase().contains(q))
      .toList();
}
