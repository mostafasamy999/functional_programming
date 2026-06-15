// ═══════════════════════════════════════════════════════════════════════════════
// OOP / IMPERATIVE VERSION — Product Catalog
//
// This is how most Flutter developers write a feature when they start out.
// It is NOT intentionally bad code — it represents real, working code that
// grows naturally over time as requirements are added. The problems arise
// gradually, and each one alone seems harmless.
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
import 'package:functional_programming/shared/mock_data.dart';

// ─── Sort option enum ─────────────────────────────────────────────────────────

enum SortOptionOop { nameAsc, nameDsc, priceAsc, priceDsc, ratingDsc }

extension SortOptionOopLabel on SortOptionOop {
  String get label => switch (this) {
        SortOptionOop.nameAsc => 'Name A→Z',
        SortOptionOop.nameDsc => 'Name Z→A',
        SortOptionOop.priceAsc => 'Price ↑',
        SortOptionOop.priceDsc => 'Price ↓',
        SortOptionOop.ratingDsc => 'Top Rated',
      };
}

// ─── Screen ───────────────────────────────────────────────────────────────────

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
  //    Added for favorites and selections, but NOT for cart changes
  //    (easy to forget when you add features incrementally).
  final List<Map<String, dynamic>> _undoStack = [];

  // ignore: prefer_final_fields
  Set<String> _selectedIds = {};
  bool _isSelectionMode = false;

  // Filter / search / sort state
  String _searchQuery = '';
  String? _selectedCategory; // null = All
  SortOptionOop _sortBy = SortOptionOop.nameAsc;

  // Pagination
  static const int _pageSize = 8;
  int _currentPage = 1;
  bool _hasMore = true;

  bool _isLoading = false;
  String? _error;

  // ─── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  // ─── Data loading ───────────────────────────────────────────────────────────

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
        if (isRefresh) {
          // ⚠️ PROBLEM 4: Refresh resets the page counter, but _currentPage
          //    was already modified by scrolling. If filters are active, the
          //    displayed slice can show the wrong segment of results.
          _currentPage = 1;
        }
        _applyFilters(); // must not forget this
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  // ─── Filtering / sorting ────────────────────────────────────────────────────

  // ⚠️ PROBLEM 5: This 35-line method lives INSIDE the widget state.
  //    You cannot call it from a test without instantiating a widget.
  //    Logic and UI are tightly coupled.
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
    //    If the user is on page 3 and then applies a new filter that returns
    //    only 5 results, displayedProducts will be EMPTY (page 3 of 5 items).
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
      _currentPage = 1; // reset here but not in _applyFilters ⚠️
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

  // ─── Favorites ──────────────────────────────────────────────────────────────

  void _toggleFavorite(String id) {
    final wasFavorite = _favoriteIds.contains(id);
    // ⚠️ Undo IS tracked here (for favorites).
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

  // ─── Multi-selection ────────────────────────────────────────────────────────

  void _toggleSelection(String id) {
    // ⚠️ PROBLEM 7: Missing setState on the REMOVE branch.
    //    Removing a selection does NOT trigger a rebuild — UI is stale.
    if (_selectedIds.contains(id)) {
      _selectedIds.remove(id); // ← No setState!
      if (_selectedIds.isEmpty) {
        setState(() => _isSelectionMode = false); // only setState for mode
      }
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

  // ─── Cart ───────────────────────────────────────────────────────────────────

  void _addToCart(MockProduct product) {
    // ⚠️ PROBLEM 8: No undo for cart actions — was never added.
    //    (Developer added favorites undo but forgot cart.)
    setState(() {
      _cartQuantities[product.id] = (_cartQuantities[product.id] ?? 0) + 1;
      _cartTotal += product.price; // ← Must keep in sync manually.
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
      // ⚠️ If product.price was changed via _editProductLocally AFTER this item
      //    was added to the cart, _cartTotal will be wrong (wrong price subtracted).
    });
  }

  // ─── Local edits (before saving to API) ─────────────────────────────────────

  void _editProductLocally(String id, String newName, double newPrice) {
    final idx = _allProducts.indexWhere((p) => p.id == id);
    if (idx == -1) return;

    // ⚠️ PROBLEM 9: We mutate the object in _allProducts directly.
    //    Now _filteredProducts and _displayedProducts hold a reference to the
    //    SAME object (via the same List.from — but MockProduct is passed by ref).
    //    The mutation is reflected everywhere BUT _cartTotal is not recalculated.
    _allProducts[idx].price = newPrice;   // direct mutation
    // _cartTotal is now stale — if product was in cart, total is WRONG.

    setState(() {
      _allProducts[idx] = _allProducts[idx].copyWith(name: newName, price: newPrice);
      _applyFilters(); // re-derives filtered/displayed lists — but cartTotal is NOT fixed
    });
  }

  // ─── Undo ───────────────────────────────────────────────────────────────────

  void _undo() {
    if (_undoStack.isEmpty) return;
    final action = _undoStack.removeLast();

    // ⚠️ PROBLEM 10: Undo must know about every action type.
    //    Adding a new action type means touching BOTH the action handler
    //    and this switch. Easy to miss. Cart has no undo at all.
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

  // ─── UI helpers ─────────────────────────────────────────────────────────────

  void _showUndoSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(label: 'Undo', onPressed: _undo),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ── Derived values computed in-line (these at least are not stored) ──────────
  int get _totalCartItems =>
      _cartQuantities.values.fold(0, (sum, qty) => sum + qty);

  // ─── Build ──────────────────────────────────────────────────────────────────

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
          IconButton(icon: const Icon(Icons.close), onPressed: _clearSelection),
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
          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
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
          _CategoryChip(label: 'All', selected: _selectedCategory == null, onTap: () => _selectCategory(null)),
          for (final cat in kCategories)
            _CategoryChip(label: cat, selected: _selectedCategory == cat, onTap: () => _selectCategory(cat)),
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
                label: Text(opt.label, style: const TextStyle(fontSize: 11)),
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
            ElevatedButton(onPressed: _loadProducts, child: const Text('Retry')),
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
            // Load-more trigger
            WidgetsBinding.instance.addPostFrameCallback((_) => _loadMore());
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final p = _displayedProducts[index];
          return _ProductCardOop(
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
    final priceCtrl = TextEditingController(text: p.price.toStringAsFixed(2));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16, right: 16, top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(p.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(p.description, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            const Text('Edit locally (before save):',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: 8),
            TextField(
              controller: priceCtrl,
              decoration: const InputDecoration(labelText: 'Price', prefixText: '\$'),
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
                    final newPrice = double.tryParse(priceCtrl.text) ?? p.price;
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
    );
  }

  void _showCartSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) => StatefulBuilder(
        // ⚠️ PROBLEM 11: We need a nested StatefulBuilder because the cart
        //    state lives in the PARENT widget. The bottom sheet can't observe
        //    parent state changes without this workaround.
        builder: (ctx, innerSetState) {
          final cartProducts = _allProducts
              .where((p) => _cartQuantities.containsKey(p.id))
              .toList();
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Cart', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: ListView(
                  children: [
                    for (final p in cartProducts)
                      ListTile(
                        title: Text(p.name),
                        subtitle: Text('\$${p.price.toStringAsFixed(2)} × ${_cartQuantities[p.id]}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: () {
                                innerSetState(() => _removeFromCart(p));
                              },
                            ),
                            Text('${_cartQuantities[p.id] ?? 0}'),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () {
                                innerSetState(() => _addToCart(p));
                              },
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
                    Text('Total: \$${_cartTotal.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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

// ─── Inline widgets ─────────────────────────────────────────────────────────
// ⚠️ PROBLEM 12: Private helper widgets in the same file break the
//    "one widget per file" rule. They're here because they depend on the
//    parent's callbacks, making them tightly coupled — they can't be reused
//    elsewhere without copying the callback signatures.

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: const Color(0xFFE53935).withValues(alpha: 0.2),
      ),
    );
  }
}

class _ProductCardOop extends StatelessWidget {
  const _ProductCardOop({
    required this.product,
    required this.isSelected,
    required this.isFavorite,
    required this.cartQty,
    required this.isSelectionMode,
    required this.onTap,
    required this.onLongPress,
    required this.onFavorite,
    required this.onAddToCart,
    required this.onRemoveFromCart,
  });

  final MockProduct product;
  final bool isSelected;
  final bool isFavorite;
  final int cartQty;
  final bool isSelectionMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onFavorite;
  final VoidCallback onAddToCart;
  final VoidCallback onRemoveFromCart;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isSelected
            ? const BorderSide(color: Color(0xFFE53935), width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              if (isSelectionMode)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Icon(
                    isSelected ? Icons.check_circle : Icons.circle_outlined,
                    color: isSelected ? const Color(0xFFE53935) : Colors.grey,
                  ),
                ),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: _categoryColor(product.category).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(_categoryIcon(product.category),
                    color: _categoryColor(product.category), size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(product.category,
                        style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 13, color: Colors.amber),
                        Text(' ${product.rating}',
                            style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        const Spacer(),
                        Text('\$${product.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Color(0xFFE53935))),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  IconButton(
                    icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite ? Colors.red : Colors.grey, size: 20),
                    onPressed: onFavorite,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(height: 4),
                  if (cartQty == 0)
                    IconButton(
                      icon: const Icon(Icons.add_shopping_cart, size: 20, color: Color(0xFFE53935)),
                      onPressed: onAddToCart,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    )
                  else
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: onRemoveFromCart,
                          child: const Icon(Icons.remove_circle, size: 18, color: Colors.grey),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text('$cartQty', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                        GestureDetector(
                          onTap: onAddToCart,
                          child: const Icon(Icons.add_circle, size: 18, color: Color(0xFFE53935)),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _categoryColor(String cat) => switch (cat) {
        'Electronics' => Colors.blue,
        'Accessories' => Colors.green,
        'Furniture' => Colors.orange,
        'Books' => Colors.purple,
        _ => Colors.grey,
      };

  IconData _categoryIcon(String cat) => switch (cat) {
        'Electronics' => Icons.devices,
        'Accessories' => Icons.cable,
        'Furniture' => Icons.chair,
        'Books' => Icons.menu_book,
        _ => Icons.inventory_2,
      };
}
