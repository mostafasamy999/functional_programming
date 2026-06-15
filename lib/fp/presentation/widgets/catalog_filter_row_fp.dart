import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:functional_programming/fp/bloc/catalog_cubit.dart';
import 'package:functional_programming/fp/domain/catalog_state.dart';
import 'package:functional_programming/fp/presentation/widgets/filter_sort_bar_fp.dart';

class CatalogFilterRowFp extends StatelessWidget {
  const CatalogFilterRowFp({super.key});

  @override
  Widget build(BuildContext context) {
    // BlocSelector: rebuilds ONLY when selectedCategory changes.
    // Sort, cart, selection, etc. do NOT cause this row to rebuild.
    return BlocSelector<CatalogCubit, CatalogState, String?>(
      selector: (state) => state.selectedCategory,
      builder: (context, selected) => FilterBarFp(
        selectedCategory: selected,
        onCategorySelected: context.read<CatalogCubit>().selectCategory,
      ),
    );
  }
}
