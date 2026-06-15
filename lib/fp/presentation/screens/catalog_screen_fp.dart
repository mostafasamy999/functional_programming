import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:functional_programming/fp/bloc/catalog_cubit.dart';
import 'package:functional_programming/fp/presentation/widgets/catalog_view_fp.dart';

class CatalogScreenFp extends StatelessWidget {
  const CatalogScreenFp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CatalogCubit()..loadProducts(),
      child: const CatalogViewFp(),
    );
  }
}
