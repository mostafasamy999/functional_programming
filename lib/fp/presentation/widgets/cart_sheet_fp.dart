import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:functional_programming/fp/bloc/catalog_cubit.dart';
import 'package:functional_programming/fp/domain/catalog_state.dart';

// Cart sheet reads directly from BLoC — no StatefulBuilder workaround needed.
// State is always the single truth emitted by the cubit.
class CartSheetFp extends StatelessWidget {
  const CartSheetFp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogCubit, CatalogState>(
      builder: (context, state) {
        final cubit = context.read<CatalogCubit>();
        final cartProducts = state.effectiveProducts
            .where((p) => state.cartQuantities.containsKey(p.id))
            .toList();

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text('Cart',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                  if (state.canUndo())
                    TextButton.icon(
                      onPressed: () {
                        cubit.undo();
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.undo, size: 16),
                      label: const Text('Undo last'),
                    ),
                ],
              ),
            ),
            if (cartProducts.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Text('Your cart is empty.',
                    style: TextStyle(color: Colors.grey)),
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.4,
                ),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final p in cartProducts)
                      ListTile(
                        title: Text(p.name),
                        subtitle: Text(
                            '\$${p.price.toStringAsFixed(2)} × ${state.cartQuantities[p.id]}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: () => cubit.removeFromCart(p.id),
                            ),
                            Text('${state.cartQuantities[p.id] ?? 0}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () => cubit.addToCart(p.id),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // cartTotal is a COMPUTED GETTER — always correct,
                  // even after local price edits. No manual sync needed.
                  Text(
                    'Total: \$${state.cartTotal.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  ElevatedButton(
                    onPressed: cartProducts.isEmpty ? null : () {},
                    child: const Text('Checkout'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
