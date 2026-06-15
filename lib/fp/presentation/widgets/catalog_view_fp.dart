import 'package:flutter/material.dart';
import 'package:functional_programming/fp/presentation/widgets/cart_fab_fp.dart';
import 'package:functional_programming/fp/presentation/widgets/catalog_app_bar_fp.dart';
import 'package:functional_programming/fp/presentation/widgets/catalog_filter_row_fp.dart';
import 'package:functional_programming/fp/presentation/widgets/catalog_search_bar_fp.dart';
import 'package:functional_programming/fp/presentation/widgets/catalog_sort_row_fp.dart';
import 'package:functional_programming/fp/presentation/widgets/product_list_fp.dart';

class CatalogViewFp extends StatelessWidget {
  const CatalogViewFp({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: CatalogAppBarFp(),
      body: Column(
        children: [
          CatalogSearchBarFp(),
          CatalogFilterRowFp(),
          CatalogSortRowFp(),
          Expanded(child: ProductListFp()),
        ],
      ),
      floatingActionButton: CartFabFp(),
    );
  }
}
