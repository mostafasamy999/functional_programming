import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:functional_programming/fp/bloc/catalog_cubit.dart';
import 'package:functional_programming/fp/domain/catalog_state.dart';
import 'package:functional_programming/fp/domain/product.dart';
import 'package:functional_programming/fp/presentation/widgets/filter_sort_bar_fp.dart';

class CatalogSortRowFp extends StatelessWidget {
  const CatalogSortRowFp({super.key});

  @override
  Widget build(BuildContext context) {
    // BlocSelector: rebuilds ONLY when sortBy changes.
    return BlocSelector<CatalogCubit, CatalogState, SortOption>(
      selector: (state) => state.sortBy,
      builder: (context, sortBy) => SortBarFp(
        current: sortBy,
        onSortSelected: context.read<CatalogCubit>().updateSort,
      ),
    );
  }
}
