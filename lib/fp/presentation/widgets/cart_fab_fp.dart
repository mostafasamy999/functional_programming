import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:functional_programming/fp/bloc/catalog_cubit.dart';
import 'package:functional_programming/fp/domain/catalog_state.dart';
import 'package:functional_programming/fp/presentation/widgets/cart_sheet_fp.dart';

class CartFabFp extends StatelessWidget {
  const CartFabFp({super.key});

  @override
  Widget build(BuildContext context) {
    // BlocSelector: rebuilds ONLY when cart count or total changes.
    // Filter, search, selection do NOT trigger a rebuild here.
    return BlocSelector<CatalogCubit, CatalogState,
        ({int totalItems, double total})>(
      selector: (state) =>
          (totalItems: state.totalCartItems, total: state.cartTotal),
      builder: (context, s) {
        if (s.totalItems == 0) return const SizedBox.shrink();

        return FloatingActionButton.extended(
          onPressed: () => showModalBottomSheet<void>(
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
