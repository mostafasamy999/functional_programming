// ═══════════════════════════════════════════════════════════════════════════════
// FP VERSION — Product Catalog Screen
//
// What this widget does:
//   • Observes CatalogState from the cubit (read-only)
//   • Dispatches user intents to the cubit (write-only via method calls)
//   • Has ZERO business logic — no filtering, no sorting, no cart math
//
// Notice what is ABSENT here compared to the OOP version:
//   • No _allProducts, _filteredProducts, _displayedProducts
//   • No _cartTotal field
//   • No _applyFilters() call
//   • No setState() anywhere
//   • No manual history tracking
//   • No StatefulBuilder workaround for nested sheets
// ═══════════════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:functional_programming/fp/bloc/catalog_cubit.dart';
import 'package:functional_programming/fp/domain/catalog_state.dart';
import 'package:functional_programming/fp/domain/product.dart';
import 'package:functional_programming/fp/presentation/widgets/cart_sheet_fp.dart';
import 'package:functional_programming/fp/presentation/widgets/empty_error_states_fp.dart';
import 'package:functional_programming/fp/presentation/widgets/filter_sort_bar_fp.dart';
import 'package:functional_programming/fp/presentation/widgets/product_card_fp.dart';

class CatalogScreenFp extends StatelessWidget {
  const CatalogScreenFp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CatalogCubit()..loadProducts(),
      child: const _CatalogView(),
    );
  }
}

class _CatalogView extends StatelessWidget {
  const _CatalogView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const _AppBarFp(),
      body: Column(
        children: const [
          _SearchBarFp(),
          _FilterRowFp(),
          _SortRowFp(),
          Expanded(child: _ProductListFp()),
        ],
      ),
      floatingActionButton: const _CartFabFp(),
    );
  }
}

// ─── AppBar: changes only when selection mode or undo availability changes ────

class _AppBarFp extends StatelessWidget implements PreferredSizeWidget {
  const _AppBarFp();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    // BlocSelector: rebuilds ONLY when these specific fields change.
    // The rest of the catalog tree is unaffected by appbar-level state.
    return BlocSelector<CatalogCubit, CatalogState,
        ({bool isSelectionMode, int selectedCount, bool canUndo})>(
      selector: (state) => (
        isSelectionMode: state.isSelectionMode,
        selectedCount: state.selectedIds.length,
        canUndo: state.canUndo(),
      ),
      builder: (context, s) {
        final cubit = context.read<CatalogCubit>();
        return AppBar(
          title: s.isSelectionMode
              ? Text('${s.selectedCount} selected')
              : const Text('Shop (FP version)'),
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          actions: [
            if (s.isSelectionMode)
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: cubit.clearSelection,
              ),
            if (s.canUndo)
              IconButton(
                icon: const Icon(Icons.undo),
                onPressed: cubit.undo,
                tooltip: 'Undo last action',
              ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => cubit.loadProducts(isRefresh: true),
            ),
          ],
        );
      },
    );
  }
}

// ─── Search bar ─────────────────────────────────────────────────────────────

class _SearchBarFp extends StatefulWidget {
  const _SearchBarFp();

  @override
  State<_SearchBarFp> createState() => _SearchBarFpState();
}

class _SearchBarFpState extends State<_SearchBarFp> {
  // TextField controller is purely local UI state — correct use of StatefulWidget.
  // It doesn't belong in CatalogState because it's not business state.
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: TextField(
        controller: _ctrl,
        decoration: InputDecoration(
          hintText: 'Search products…',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _ctrl.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _ctrl.clear();
                    context.read<CatalogCubit>().updateSearch('');
                  },
                )
              : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
        ),
        onChanged: (q) {
          setState(() {}); // only for the clear-button visibility
          context.read<CatalogCubit>().updateSearch(q);
        },
      ),
    );
  }
}

// ─── Filter bar ─────────────────────────────────────────────────────────────

class _FilterRowFp extends StatelessWidget {
  const _FilterRowFp();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<CatalogCubit, CatalogState, String?>(
      selector: (state) => state.selectedCategory,
      builder: (context, selected) => FilterBarFp(
        selectedCategory: selected,
        onCategorySelected: context.read<CatalogCubit>().selectCategory,
      ),
    );
  }
}

// ─── Sort bar ────────────────────────────────────────────────────────────────

class _SortRowFp extends StatelessWidget {
  const _SortRowFp();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<CatalogCubit, CatalogState, SortOption>(
      selector: (state) => state.sortBy,
      builder: (context, sortBy) => SortBarFp(
        current: sortBy,
        onSortSelected: context.read<CatalogCubit>().updateSort,
      ),
    );
  }
}

// ─── Product list ────────────────────────────────────────────────────────────

class _ProductListFp extends StatelessWidget {
  const _ProductListFp();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogCubit, CatalogState>(
      builder: (context, state) {
        final cubit = context.read<CatalogCubit>();

        return switch (state.loadState) {
          CatalogInitial() || CatalogLoading() when state.allProducts.isEmpty =>
            const Center(child: CircularProgressIndicator()),
          CatalogError(:final message) when state.allProducts.isEmpty =>
            ErrorStateFp(
              message: message,
              onRetry: () => cubit.loadProducts(),
            ),
          _ => _buildList(context, state, cubit),
        };
      },
    );
  }

  Widget _buildList(BuildContext context, CatalogState state, CatalogCubit cubit) {
    final items = state.paginatedProducts;

    if (items.isEmpty) {
      return const EmptyStateFp(message: 'No products match your filters.');
    }

    return RefreshIndicator(
      onRefresh: () => cubit.loadProducts(isRefresh: true),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: items.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == items.length) {
            WidgetsBinding.instance
                .addPostFrameCallback((_) => cubit.loadMore());
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final p = items[index];
          return ProductCardFp(
            product: p,
            isSelected: state.selectedIds.contains(p.id),
            isFavorite: state.favoriteIds.contains(p.id),
            cartQty: state.cartQuantities[p.id] ?? 0,
            isSelectionMode: state.isSelectionMode,
            hasPendingEdit: state.pendingEdits.containsKey(p.id),
            onTap: () {
              if (state.isSelectionMode) {
                cubit.toggleSelection(p.id);
              } else {
                _showProductDetail(context, p, state, cubit);
              }
            },
            onLongPress: () => cubit.toggleSelection(p.id),
            onFavorite: () {
              cubit.toggleFavorite(p.id);
              final isFav = state.favoriteIds.contains(p.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isFav ? 'Removed from favourites' : 'Added to favourites'),
                  action: SnackBarAction(label: 'Undo', onPressed: cubit.undo),
                  duration: const Duration(seconds: 3),
                ),
              );
            },
            onAddToCart: () => cubit.addToCart(p.id),
            onRemoveFromCart: () => cubit.removeFromCart(p.id),
          );
        },
      ),
    );
  }

  void _showProductDetail(
    BuildContext context,
    Product product,
    CatalogState state,
    CatalogCubit cubit,
  ) {
    // We snapshot the current values for the form controllers.
    // These are local UI state — they belong here, not in CatalogState.
    final effective = state.pendingEdits[product.id] ?? product;
    final nameCtrl = TextEditingController(text: effective.name);
    final priceCtrl =
        TextEditingController(text: effective.price.toStringAsFixed(2));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
          left: 16, right: 16, top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(effective.name,
                style: Theme.of(sheetCtx).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(effective.description,
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            const Text('Edit locally (before save to server):',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: priceCtrl,
              decoration: const InputDecoration(
                  labelText: 'Price', prefixText: '\$'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (state.pendingEdits.containsKey(product.id))
                  TextButton(
                    onPressed: () {
                      cubit.discardLocalEdit(product.id);
                      Navigator.pop(sheetCtx);
                    },
                    child: const Text('Discard edit',
                        style: TextStyle(color: Colors.red)),
                  ),
                TextButton(
                  onPressed: () => Navigator.pop(sheetCtx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final newPrice =
                        double.tryParse(priceCtrl.text) ?? effective.price;
                    // This pushes the WHOLE current state to history first,
                    // so the edit is trivially undoable.
                    cubit.editProductLocally(product.id, nameCtrl.text, newPrice);
                    Navigator.pop(sheetCtx);
                  },
                  child: const Text('Apply local edit'),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
    priceCtrl.dispose();
  }
}

// ─── Cart FAB ────────────────────────────────────────────────────────────────

class _CartFabFp extends StatelessWidget {
  const _CartFabFp();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<CatalogCubit, CatalogState,
        ({int totalItems, double total})>(
      selector: (state) =>
          (totalItems: state.totalCartItems, total: state.cartTotal),
      builder: (context, s) {
        if (s.totalItems == 0) return const SizedBox.shrink();
        return FloatingActionButton.extended(
          onPressed: () => showModalBottomSheet(
            context: context,
            builder: (_) => BlocProvider.value(
              value: context.read<CatalogCubit>(),
              child: const CartSheetFp(),
            ),
          ),
          backgroundColor: const Color(0xFF1565C0),
          icon: const Icon(Icons.shopping_cart, color: Colors.white),
          label: Text(
            '${s.totalItems} items · \$${s.total.toStringAsFixed(2)}',
            style: const TextStyle(color: Colors.white),
          ),
        );
      },
    );
  }
}
