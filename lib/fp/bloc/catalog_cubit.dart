// ═══════════════════════════════════════════════════════════════════════════════
// FP Cubit: CatalogCubit
//
// RESPONSIBILITIES:
//   1. Side-effect boundary — the ONLY place async/IO happens.
//   2. State transition orchestrator — maps user intents to new states.
//
// KEY FP PRINCIPLES:
//
//   • Every method transforms (state → newState) using copyWith.
//     No mutation ever occurs.
//
//   • Undo push happens in one place: _pushHistory().
//     Every undoable action calls _pushHistory() BEFORE modifying state.
//     This is impossible to forget for "some" actions — it's a pattern, not
//     a manually-maintained list (unlike the OOP version).
//
//   • Business logic is expressed as: "given current state, produce next state."
//     This makes every method unit-testable without Flutter or a widget tree.
//
//   • UI does NOT call business logic. UI calls cubit methods. Cubit methods
//     emit new states. UI reads state — it never writes it.
// ═══════════════════════════════════════════════════════════════════════════════

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:functional_programming/fp/domain/catalog_state.dart';
import 'package:functional_programming/fp/domain/product.dart';
import 'package:functional_programming/shared/mock_data.dart';

class CatalogCubit extends Cubit<CatalogState> {
  CatalogCubit() : super(const CatalogState());

  // ── Helper: pushes current state into history before a mutation ─────────────
  CatalogState _pushHistory(CatalogState current) =>
      current.copyWith(history: [...current.history, current]);

  // ─── Loading ────────────────────────────────────────────────────────────────

  Future<void> loadProducts({bool isRefresh = false}) async {
    emit(state.copyWith(loadState: const CatalogLoading()));
    try {
      final mocks = await fetchProducts();
      final products = mocks.map(productFromMock).toList();
      emit(state.copyWith(
        loadState: const CatalogReady(),
        allProducts: products,
        // On refresh, clear pending edits too — the server is the source of truth.
        pendingEdits: isRefresh ? {} : state.pendingEdits,
        currentPage: 1,
        // Clear history on refresh (can't undo past a data reset).
        history: isRefresh ? [] : state.history,
      ));
    } catch (e) {
      emit(state.copyWith(loadState: CatalogError(e.toString())));
    }
  }

  // ─── Pagination ──────────────────────────────────────────────────────────────

  void loadMore() {
    if (!state.hasMore) return;
    emit(state.copyWith(currentPage: state.currentPage + 1));
  }

  // ─── Search / Filter / Sort ──────────────────────────────────────────────────
  // These are pure transforms: they do nothing except produce a new state.
  // No async, no side effects, no UI code.

  void updateSearch(String query) {
    // Reset to page 1 when search changes — always correct, impossible to forget.
    emit(state.copyWith(searchQuery: query, currentPage: 1));
  }

  void selectCategory(String? category) {
    emit(state.copyWith(
      selectedCategory: category,
      clearCategory: category == null,
      currentPage: 1,
    ));
  }

  void updateSort(SortOption sort) {
    emit(state.copyWith(sortBy: sort));
  }

  // ─── Multi-selection ─────────────────────────────────────────────────────────

  void toggleSelection(String id) {
    // Every branch uses setState — impossible to have the missing-setState bug.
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

  // ─── Favourites ─────────────────────────────────────────────────────────────

  void toggleFavorite(String id) {
    // Push history BEFORE the change — undo will restore this exact state.
    final withHistory = _pushHistory(state);
    final newFavs = Set<String>.from(state.favoriteIds);
    if (newFavs.contains(id)) {
      newFavs.remove(id);
    } else {
      newFavs.add(id);
    }
    emit(withHistory.copyWith(favoriteIds: newFavs));
  }

  // ─── Cart ────────────────────────────────────────────────────────────────────

  void addToCart(String productId) {
    // Push history — cart changes are now also undoable, with ZERO extra code.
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
    // Push history — edit is undoable.
    final withHistory = _pushHistory(state);

    // We overlay the edit on top of the original product.
    // The original in allProducts is NEVER touched.
    // cartTotal will automatically reflect the new price because it reads
    // from effectiveProducts (which applies pendingEdits).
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

  // ─── Undo ────────────────────────────────────────────────────────────────────

  void undo() {
    if (state.history.isEmpty) return;
    // Restore the ENTIRE previous state — not just one field.
    // This works for every undoable action automatically.
    final previous = state.history.last;
    emit(previous);
  }
}
