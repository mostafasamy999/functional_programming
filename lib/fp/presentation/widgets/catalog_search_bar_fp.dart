import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:functional_programming/fp/bloc/catalog_cubit.dart';

class CatalogSearchBarFp extends StatefulWidget {
  const CatalogSearchBarFp({super.key});

  @override
  State<CatalogSearchBarFp> createState() => _CatalogSearchBarFpState();
}

class _CatalogSearchBarFpState extends State<CatalogSearchBarFp> {
  // TextEditingController is local UI state — it does NOT belong in CatalogState
  // because it has no business meaning. The query string does; the controller doesn't.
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
          contentPadding:
              const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
        ),
        onChanged: (q) {
          setState(() {}); // only to show/hide the clear button
          context.read<CatalogCubit>().updateSearch(q);
        },
      ),
    );
  }
}
