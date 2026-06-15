// ═══════════════════════════════════════════════════════════════════════════════
// OOP / IMPERATIVE VERSION — Product Catalog
//
// PROBLEMS deliberately shown (look for ⚠️ markers):
//   1. Triple-copy state: allProducts → filteredProducts → displayedProducts
//   2. Derived value stored as field: _cartTotal can diverge from reality
//   3. Undo added only for SOME operations — easy to forget
//   4. Logic inside the widget state: impossible to unit-test without Flutter
//   5. Missing setState causes silent UI desync
//   6. Local edits mutate shared data, breaking cartTotal
//   7. Pagination counter survives filter changes — wrong page shown
// ═══════════════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:functional_programming/oop/sort_option_oop.dart';
import 'package:functional_programming/oop/widgets/category_chip_oop.dart';
import 'package:functional_programming/oop/widgets/product_card_oop.dart';
import 'package:functional_programming/shared/mock_data.dart';

class CatalogScreenOop extends StatefulWidget {
  const CatalogScreenOop({super.key});

  @override
  State<CatalogScreenOop> createState() => _CatalogScreenOopState();
}

class _CatalogScreenOopState extends State<CatalogScreenOop> {
  // ────────────────────────────────────────────────────────────────────────────
  // ⚠️ PROBLEM 1: Scattered state — three separate lists for one dataset.
  //    When _allProducts changes, you MUST manually update both others.
  //    Forgetting a call to _applyFilters() leaves the UI stale.
  // ────────────────────────────────────────────────────────────────────────────
  List<MockProduct> _allProducts = [];
  List<MockProduct> _filteredProducts = [];   // derived — should not be stored
  List<MockProduct> _displayedProducts = [];  // derived — should not be stored

  // ⚠️ PROBLEM 2: _cartTotal is a *derived* value stored as a field.
  //    Every add/remove operation must update it manually.
  //    One missed update = wrong total shown to the user.
  // ignore: prefer_final_fields — intentionally non-final for educational contrast.
  Map<String, int> _cartQuantities = {};
  double _cartTotal = 0.0; // ← This will go wrong after local price edits.

  // ignore: prefer_final_fields
  Set<String> _favoriteIds = {};

  // ⚠️ PROBLEM 3: Undo stack only covers SOME actions.
  //    Added for favorites and selections, but NOT for cart changes.
  final List<Map<String, dynamic>> _undoStack = [];

  // ignore: prefer_final_fields
  Set<String> _selectedIds = {};
  bool _isSelectionMode = false;

  String _searchQuery = '';
  String? _selectedCategory;
  SortOptionOop _sortBy = SortOptionOop.nameAsc;

  static const int _pageSize = 8;
  int _currentPage = 1;
  bool _hasMore = true;

  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts({bool isRefresh = false}) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final products = await fetchProducts();
      setState(() {
        _allProducts = products;
        _isLoading = false;
        if (isRefresh) _currentPage = 1;
        _applyFilters();
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  // ⚠️ PROBLEM 5: This method lives INSIDE the widget state.
  //    You cannot call it from a unit test without instantiating a widget.
  void _applyFilters() {
    var result = List<MockProduct>.from(_allProducts);

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result
          .where((p) =>
              p.name.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q))
          .toList();
    }

    if (_selectedCategory != null) {
      result = result.where((p) => p.category == _selectedCategory).toList();
    }

    result.sort((a, b) => switch (_sortBy) {
          SortOptionOop.nameAsc => a.name.compareTo(b.name),
          SortOptionOop.nameDsc => b.name.compareTo(a.name),
          SortOptionOop.priceAsc => a.price.compareTo(b.price),
          SortOptionOop.priceDsc => b.price.compareTo(a.price),
          SortOptionOop.ratingDsc => b.rating.compareTo(a.rating),
        });

    // ⚠️ PROBLEM 6: _currentPage is NOT reset here.
    _filteredProducts = result;
    _displayedProducts = result.take(_currentPage * _pageSize).toList();
    _hasMore = result.length > _currentPage * _pageSize;
  }

  void _loadMore() {
    setState(() {
      _currentPage++;
      _displayedProducts =
          _filteredProducts.take(_currentPage * _pageSize).toList();
      _hasMore = _filteredProducts.length > _currentPage * _pageSize;
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      _currentPage = 1;
      _applyFilters();
    });
  }

  void _selectCategory(String? category) {
    setState(() {
      _selectedCategory = category;
      _currentPage = 1;
      _applyFilters();
    });
  }

  void _selectSort(SortOptionOop sort) {
    setState(() {
      _sortBy = sort;
      _applyFilters();
    });
  }

  void _toggleFavorite(String id) {
    final wasFavorite = _favoriteIds.contains(id);
    _undoStack.add({'type': 'favorite', 'id': id, 'was': wasFavorite});
    setState(() {
      if (wasFavorite) {
        _favoriteIds.remove(id);
      } else {
        _favoriteIds.add(id);
      }
    });
    _showUndoSnackbar('Favorite ${wasFavorite ? 'removed' : 'added'}');
  }

  void _toggleSelection(String id) {
    // ⚠️ PROBLEM 7: Missing setState on the REMOVE branch — UI stays stale.
    if (_selectedIds.contains(id)) {
      _selectedIds.remove(id); // ← No setState!
      if (_selectedIds.isEmpty) setState(() => _isSelectionMode = false);
    } else {
      setState(() {
        _isSelectionMode = true;
        _selectedIds.add(id);
        _undoStack.add({'type': 'selection', 'id': id});
      });
    }
  }

  void _clearSelection() {
    setState(() {
      _selectedIds.clear();
      _isSelectionMode = false;
    });
  }

  void _addToCart(MockProduct product) {
    // ⚠️ PROBLEM 8: No undo for cart — developer forgot to add it.
    setState(() {
      _cartQuantities[product.id] = (_cartQuantities[product.id] ?? 0) + 1;
      _cartTotal += product.price;
    });
  }

  void _removeFromCart(MockProduct product) {
    final qty = _cartQuantities[product.id] ?? 0;
    if (qty == 0) return;
    setState(() {
      if (qty == 1) {
        _cartQuantities.remove(product.id);
      } else {
        _cartQuantities[product.id] = qty - 1;
      }
      _cartTotal -= product.price;
      // ⚠️ If price was locally edited after adding to cart, this subtraction is wrong.
    });
  }

  void _editProductLocally(String id, String newName, double newPrice) {
    final idx = _allProducts.indexWhere((p) => p.id == id);
    if (idx == -1) return;
    // ⚠️ PROBLEM 9: Direct mutation then replace — _cartTotal is NOT recalculated.
    setState(() {
      _allProducts[idx] =
          _allProducts[idx].copyWith(name: newName, price: newPrice);
      _applyFilters();
    });
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    final action = _undoStack.removeLast();
    // ⚠️ PROBLEM 10: Every new action type must be manually added here.
    setState(() {
      switch (action['type']) {
        case 'favorite':
          final id = action['id'] as String;
          final was = action['was'] as bool;
          if (was) {
            _favoriteIds.add(id);
          } else {
            _favoriteIds.remove(id);
          }
        case 'selection':
          _selectedIds.remove(action['id']);
          if (_selectedIds.isEmpty) _isSelectionMode = false;
      }
    });
  }

  void _showUndoSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(label: 'Undo', onPressed: _undo),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  int get _totalCartItems =>
      _cartQuantities.values.fold(0, (sum, qty) => sum + qty);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildFilterBar(),
          _buildSortBar(),
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: _totalCartItems > 0 ? _buildCartFab() : null,
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: _isSelectionMode
          ? Text('${_selectedIds.length} selected')
          : const Text('Shop (OOP version)'),
      backgroundColor: const Color(0xFFE53935),
      foregroundColor: Colors.white,
      actions: [
        if (_isSelectionMode)
          IconButton(
              icon: const Icon(Icons.close), onPressed: _clearSelection),
        if (_undoStack.isNotEmpty)
          IconButton(icon: const Icon(Icons.undo), onPressed: _undo),
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () => _loadProducts(isRefresh: true),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search products…',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
        ),
        onChanged: _onSearchChanged,
      ),
    );
  }

  Widget _buildFilterBar() {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          CategoryChipOop(
              label: 'All',
              selected: _selectedCategory == null,
              onTap: () => _selectCategory(null)),
          for (final cat in kCategories)
            CategoryChipOop(
                label: cat,
                selected: _selectedCategory == cat,
                onTap: () => _selectCategory(cat)),
        ],
      ),
    );
  }

  Widget _buildSortBar() {
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          for (final opt in SortOptionOop.values)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label:
                    Text(opt.label, style: const TextStyle(fontSize: 11)),
                selected: _sortBy == opt,
                onSelected: (_) => _selectSort(opt),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _allProducts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _allProducts.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
                onPressed: _loadProducts, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (!_isLoading && _displayedProducts.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 48, color: Colors.grey),
            SizedBox(height: 12),
            Text('No products match your filters.',
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadProducts(isRefresh: true),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _displayedProducts.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _displayedProducts.length) {
            WidgetsBinding.instance
                .addPostFrameCallback((_) => _loadMore());
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final p = _displayedProducts[index];
          return ProductCardOop(
            product: p,
            isSelected: _selectedIds.contains(p.id),
            isFavorite: _favoriteIds.contains(p.id),
            cartQty: _cartQuantities[p.id] ?? 0,
            isSelectionMode: _isSelectionMode,
            onTap: () {
              if (_isSelectionMode) {
                _toggleSelection(p.id);
              } else {
                _showProductDetail(p);
              }
            },
            onLongPress: () => _toggleSelection(p.id),
            onFavorite: () => _toggleFavorite(p.id),
            onAddToCart: () => _addToCart(p),
            onRemoveFromCart: () => _removeFromCart(p),
          );
        },
      ),
    );
  }

  Widget _buildCartFab() {
    return FloatingActionButton.extended(
      onPressed: _showCartSheet,
      backgroundColor: const Color(0xFFE53935),
      icon: const Icon(Icons.shopping_cart, color: Colors.white),
      label: Text(
        '$_totalCartItems items · \$${_cartTotal.toStringAsFixed(2)}',
        style: const TextStyle(color: Colors.white),
      ),
    );
  }

  void _showProductDetail(MockProduct p) {
    final nameCtrl = TextEditingController(text: p.name);
    final priceCtrl =
        TextEditingController(text: p.price.toStringAsFixed(2));

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(p.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(p.description,
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            const Text('Edit locally (before save):',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
                controller: nameCtrl,
                decoration:
                    const InputDecoration(labelText: 'Name')),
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
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final newPrice =
                        double.tryParse(priceCtrl.text) ?? p.price;
                    _editProductLocally(p.id, nameCtrl.text, newPrice);
                    Navigator.pop(context);
                  },
                  child: const Text('Apply local edit'),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    ).whenComplete(() {
      nameCtrl.dispose();
      priceCtrl.dispose();
    });
  }

  void _showCartSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) => StatefulBuilder(
        // ⚠️ PROBLEM 11: StatefulBuilder workaround needed because the cart
        //    state lives in the parent widget, not an observable stream.
        builder: (ctx, innerSetState) {
          final cartProducts = _allProducts
              .where((p) => _cartQuantities.containsKey(p.id))
              .toList();
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Cart',
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: ListView(
                  children: [
                    for (final p in cartProducts)
                      ListTile(
                        title: Text(p.name),
                        subtitle: Text(
                            '\$${p.price.toStringAsFixed(2)} × ${_cartQuantities[p.id]}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: () =>
                                  innerSetState(() => _removeFromCart(p)),
                            ),
                            Text('${_cartQuantities[p.id] ?? 0}'),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () =>
                                  innerSetState(() => _addToCart(p)),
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
                    // ⚠️ _cartTotal is the stored field — could be wrong after local edits.
                    Text(
                      'Total: \$${_cartTotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    ElevatedButton(
                      onPressed: () {},
                      child: const Text('Checkout'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
