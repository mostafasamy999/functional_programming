import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:functional_programming/fp/bloc/catalog_cubit.dart';
import 'package:functional_programming/fp/domain/catalog_state.dart';

class CatalogAppBarFp extends StatelessWidget implements PreferredSizeWidget {
  const CatalogAppBarFp({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    // BlocSelector: rebuilds ONLY when selection mode or undo availability changes.
    // A cart update does NOT cause this bar to rebuild.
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
