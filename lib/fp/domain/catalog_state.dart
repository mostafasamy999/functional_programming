// ═══════════════════════════════════════════════════════════════════════════════
// FP Core: CatalogState
//
// KEY PRINCIPLES:
//
// 1. IMMUTABILITY — every field is final. copyWith returns a new instance.
//
// 2. DERIVED DATA — filteredProducts, cartTotal, etc. are computed getters.
//    They cannot go stale because they read directly from their source fields.
//
// 3. REAL SERVER PAGINATION — allProducts accumulates pages as they arrive
//    from the server. hasMore and nextPage come from the server response.
//    The old fake "take(page * size)" trick is gone.
//
// 4. SEPARATE LOADING STATES:
//    • loadState covers initial load (full-screen spinner / error).
//    • isLoadingMore / loadMoreError cover the bottom-of-list experience.
//    They are independent so the UI can render them separately.
//
// 5. UNDO FOR FREE — every undoable action pushes the whole state to history.
// ═══════════════════════════════════════════════════════════════════════════════

import 'package:equatable/equatable.dart';
import 'product.dart';

// ─── Sealed load state (initial page) ────────────────────────────────────────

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

// ─── State ───────────────────────────────────────────────────────────────────

class CatalogState extends Equatable {
  const CatalogState({
    this.loadState = const CatalogInitial(),
    this.allProducts = const [],
    this.pendingEdits = const {},
    this.searchQuery = '',
    this.selectedCategory,
    this.sortBy = SortOption.nameAsc,
    this.selectedIds = const {},
    this.isSelectionMode = false,
    this.favoriteIds = const {},
    this.cartQuantities = const {},
    // ── Real server pagination fields ──────────────────────────────────────
    this.nextPage = 1,       // next page number to request from server
    this.hasMore = false,    // set by server; false until first page loads
    this.isLoadingMore = false,
    this.loadMoreError,
    // ── Undo ──────────────────────────────────────────────────────────────
    this.history = const [],
  });

  final CatalogLoadState loadState;

  // ── RAW DATA ──────────────────────────────────────────────────────────────
  // Grows as pages arrive. Each loadMore() appends a new page here.
  final List<Product> allProducts;

  // Overlay of local edits. Original allProducts is never modified.
  final Map<String, Product> pendingEdits;

  // ── FILTER / SORT INPUTS ──────────────────────────────────────────────────
  final String searchQuery;
  final String? selectedCategory;
  final SortOption sortBy;

  // ── SELECTION ─────────────────────────────────────────────────────────────
  final Set<String> selectedIds;
  final bool isSelectionMode;

  // ── FAVOURITES ────────────────────────────────────────────────────────────
  final Set<String> favoriteIds;

  // ── CART ──────────────────────────────────────────────────────────────────
  final Map<String, int> cartQuantities;

  // ── REAL SERVER PAGINATION ────────────────────────────────────────────────
  final int nextPage;
  final bool hasMore;
  final bool isLoadingMore;
  final String? loadMoreError; // non-null when the last loadMore() failed

  // ── UNDO ──────────────────────────────────────────────────────────────────
  final List<CatalogState> history;

  // ═══════════════════════════════════════════════════════════════════════════
  // DERIVED GETTERS
  // ═══════════════════════════════════════════════════════════════════════════

  // Applies pending local edits as a view-layer overlay.
  List<Product> get effectiveProducts =>
      allProducts.map((p) => pendingEdits[p.id] ?? p).toList();

  // Applies client-side search → category filter → sort on ALL accumulated pages.
  // Note: filters run on whatever pages have been loaded so far. If the user
  // applies a filter before all pages arrive, only loaded products are searched.
  // A production app would re-fetch page 1 with server-side filter params instead.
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

  // Cart total — always recomputed from effective prices. Never stale.
  double get cartTotal {
    double total = 0.0;
    for (final entry in cartQuantities.entries) {
      final product = effectiveProducts.firstWhere(
        (p) => p.id == entry.key,
        orElse: () => const Product(
            id: '', name: '', category: '', price: 0,
            rating: 0, reviewCount: 0, description: ''),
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
  // copyWith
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
    int? nextPage,
    bool? hasMore,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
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
        nextPage: nextPage ?? this.nextPage,
        hasMore: hasMore ?? this.hasMore,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        loadMoreError: clearLoadMoreError ? null : (loadMoreError ?? this.loadMoreError),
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
        nextPage,
        hasMore,
        isLoadingMore,
        loadMoreError,
        history,
      ];
}

// ═══════════════════════════════════════════════════════════════════════════════
// PURE FUNCTIONS — no state, no side effects, directly testable.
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
    category == null
        ? products
        : products.where((p) => p.category == category).toList();

List<Product> searchProducts(List<Product> products, String query) {
  if (query.isEmpty) return products;
  final q = query.toLowerCase();
  return products
      .where((p) =>
          p.name.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q))
      .toList();
}
