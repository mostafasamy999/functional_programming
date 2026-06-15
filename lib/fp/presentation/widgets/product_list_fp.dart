import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:functional_programming/fp/bloc/catalog_cubit.dart';
import 'package:functional_programming/fp/domain/catalog_state.dart';
import 'package:functional_programming/fp/domain/product.dart';
import 'package:functional_programming/fp/presentation/widgets/empty_error_states_fp.dart';
import 'package:functional_programming/fp/presentation/widgets/product_card_fp.dart';

class ProductListFp extends StatelessWidget {
  const ProductListFp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogCubit, CatalogState>(
      builder: (context, state) {
        final cubit = context.read<CatalogCubit>();

        return switch (state.loadState) {
          CatalogInitial() ||
          CatalogLoading() when state.allProducts.isEmpty =>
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

  Widget _buildList(
      BuildContext context, CatalogState state, CatalogCubit cubit) {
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
                  content: Text(
                      isFav ? 'Removed from favourites' : 'Added to favourites'),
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
    final effective = state.pendingEdits[product.id] ?? product;
    final nameCtrl = TextEditingController(text: effective.name);
    final priceCtrl =
        TextEditingController(text: effective.price.toStringAsFixed(2));

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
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
                    cubit.editProductLocally(
                        product.id, nameCtrl.text, newPrice);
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
    // Fix: dispose controllers only AFTER the sheet closes, not immediately.
    ).whenComplete(() {
      nameCtrl.dispose();
      priceCtrl.dispose();
    });
  }
}
