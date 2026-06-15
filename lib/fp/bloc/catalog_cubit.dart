// ═══════════════════════════════════════════════════════════════════════════════
// FP Cubit: CatalogCubit
//
// RESPONSIBILITIES:
//   1. Side-effect boundary — the ONLY place async / IO happens.
//   2. State transition orchestrator — maps user intents to new states.
//
// PAGINATION DESIGN:
//   • loadProducts()  → always fetches page 1. Replaces allProducts.
//   • loadMore()      → fetches the next page. Appends to allProducts.
//   • hasMore / nextPage come from the server response (PageResult).
//   • isLoadingMore is a separate flag so the full-screen loader and the
//     bottom-of-list loader can be styled independently.
//   • loadMoreError holds the message if loadMore() fails. The full-screen
//     error (CatalogError) only triggers when the very first page fails.
// ═══════════════════════════════════════════════════════════════════════════════

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:functional_programming/fp/domain/catalog_state.dart';
import 'package:functional_programming/fp/domain/product.dart';
import 'package:functional_programming/shared/mock_data.dart';

class CatalogCubit extends Cubit<CatalogState> {
  CatalogCubit() : super(const CatalogState());

  // ── Helper: push current state to history before any undoable change ─────────
  CatalogState _pushHistory(CatalogState current) =>
      current.copyWith(history: [...current.history, current]);

  // ─── Initial / refresh load ──────────────────────────────────────────────────

  Future<void> loadProducts({bool isRefresh = false}) async {
    // Show full-screen spinner. Keep existing products visible during refresh
    // so the user doesn't see a blank screen while waiting.
    emit(state.copyWith(loadState: const CatalogLoading()));

    try {
      final page = await fetchProductPage(page: 1);
      final products = page.items.map(productFromMock).toList();

      emit(state.copyWith(
        loadState: const CatalogReady(),
        allProducts: products,           // replace, not append
        pendingEdits: isRefresh ? {} : state.pendingEdits,
        nextPage: 2,                     // page 1 done → next is page 2
        hasMore: page.hasNextPage,       // from server
        isLoadingMore: false,
        clearLoadMoreError: true,
        history: isRefresh ? [] : state.history,
      ));
    } catch (e) {
      // Full-screen error: only shown when page 1 completely fails.
      emit(state.copyWith(loadState: CatalogError(e.toString())));
    }
  }

  // ─── Load next page (append) ─────────────────────────────────────────────────

  Future<void> loadMore() async {
    // Guard: never start a second request while one is running, and stop
    // if the server already told us there are no more pages.
    if (state.isLoadingMore || !state.hasMore) return;

    // Show the bottom spinner. Keep all existing products — only the footer changes.
    emit(state.copyWith(
      isLoadingMore: true,
      clearLoadMoreError: true,
    ));

    try {
      final page = await fetchProductPage(page: state.nextPage);
      final newProducts = [
        ...state.allProducts,
        ...page.items.map(productFromMock),
      ];

      emit(state.copyWith(
        allProducts: newProducts,        // append to existing
        nextPage: state.nextPage + 1,
        hasMore: page.hasNextPage,       // from server
        isLoadingMore: false,
      ));
    } catch (e) {
      // Bottom-of-list error. Does NOT replace the whole screen.
      // The user sees the list + a "Failed to load, tap to retry" slot.
      emit(state.copyWith(
        isLoadingMore: false,
        loadMoreError: 'Failed to load more. Tap to retry.',
      ));
    }
  }

  // ─── Search / Filter / Sort ──────────────────────────────────────────────────
  // Pure transforms: produce a new state, no async, no side effects.

  void updateSearch(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  void selectCategory(String? category) {
    emit(state.copyWith(
      selectedCategory: category,
      clearCategory: category == null,
    ));
  }

  void updateSort(SortOption sort) {
    emit(state.copyWith(sortBy: sort));
  }

  // ─── Multi-selection ─────────────────────────────────────────────────────────

  void toggleSelection(String id) {
    final newSelected = Set<String>.from(state.selectedIds);
    if (newSelected.contains(id)) {
      newSelected.remove(id);
    } else {
      newSelected.add(id);
    }
    emit(state.copyWith(
      selectedIds: newSelected,
      isSelectionMode: newSelected.isNotEmpty,
    ));
  }

  void clearSelection() {
    emit(state.copyWith(selectedIds: {}, isSelectionMode: false));
  }

  // ─── Favourites ──────────────────────────────────────────────────────────────

  void toggleFavorite(String id) {
    final withHistory = _pushHistory(state);
    final newFavs = Set<String>.from(state.favoriteIds);
    if (newFavs.contains(id)) {
      newFavs.remove(id);
    } else {
      newFavs.add(id);
    }
    emit(withHistory.copyWith(favoriteIds: newFavs));
  }

  // ─── Cart ─────────────────────────────────────────────────────────────────────

  void addToCart(String productId) {
    final withHistory = _pushHistory(state);
    final newCart = Map<String, int>.from(state.cartQuantities);
    newCart[productId] = (newCart[productId] ?? 0) + 1;
    emit(withHistory.copyWith(cartQuantities: newCart));
  }

  void removeFromCart(String productId) {
    final withHistory = _pushHistory(state);
    final newCart = Map<String, int>.from(state.cartQuantities);
    final qty = newCart[productId] ?? 0;
    if (qty <= 1) {
      newCart.remove(productId);
    } else {
      newCart[productId] = qty - 1;
    }
    emit(withHistory.copyWith(cartQuantities: newCart));
  }

  // ─── Local edits ─────────────────────────────────────────────────────────────

  void editProductLocally(String id, String newName, double newPrice) {
    final withHistory = _pushHistory(state);
    final original = state.allProducts.firstWhere((p) => p.id == id);
    final edited = original.copyWith(name: newName, price: newPrice);
    final newEdits = Map<String, Product>.from(state.pendingEdits);
    newEdits[id] = edited;
    emit(withHistory.copyWith(pendingEdits: newEdits));
  }

  void discardLocalEdit(String id) {
    final withHistory = _pushHistory(state);
    final newEdits = Map<String, Product>.from(state.pendingEdits)..remove(id);
    emit(withHistory.copyWith(pendingEdits: newEdits));
  }

  // ─── Undo ─────────────────────────────────────────────────────────────────────

  void undo() {
    if (state.history.isEmpty) return;
    emit(state.history.last);
  }
}
