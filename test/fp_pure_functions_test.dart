// ═══════════════════════════════════════════════════════════════════════════════
// FP UNIT TESTS — Pure functions and state transitions
//
// KEY POINT: Every test below runs without a widget tree, without Flutter,
// and without any UI setup. They are fast and deterministic.
//
// Try doing the same for the OOP version: you cannot test _applyFilters()
// without instantiating _CatalogScreenOopState, which requires a widget tree.
// ═══════════════════════════════════════════════════════════════════════════════

import 'package:flutter_test/flutter_test.dart';
import 'package:functional_programming/fp/domain/catalog_state.dart';
import 'package:functional_programming/fp/domain/product.dart';

// Test fixtures — no widget, no context, just data.
const _p1 = Product(
    id: '1', name: 'Alpha Widget', category: 'Electronics',
    price: 50.0, rating: 4.0, reviewCount: 100, description: 'First product');
const _p2 = Product(
    id: '2', name: 'Beta Gadget', category: 'Books',
    price: 25.0, rating: 4.8, reviewCount: 200, description: 'Second product');
const _p3 = Product(
    id: '3', name: 'Gamma Device', category: 'Electronics',
    price: 150.0, rating: 3.5, reviewCount: 50, description: 'Third product');

const _products = [_p1, _p2, _p3];

CatalogState _stateWith(List<Product> products) =>
    CatalogState(allProducts: products, loadState: CatalogReady());

void main() {
  // ─── Pure function tests ───────────────────────────────────────────────────

  group('searchProducts pure function', () {
    test('returns all when query is empty', () {
      final result = searchProducts(_products, '');
      expect(result, equals(_products));
    });

    test('filters by name substring case-insensitively', () {
      final result = searchProducts(_products, 'alpha');
      expect(result, [_p1]);
    });

    test('filters by description', () {
      final result = searchProducts(_products, 'second product');
      expect(result, [_p2]);
    });

    test('returns empty list when nothing matches', () {
      final result = searchProducts(_products, 'zzz');
      expect(result, isEmpty);
    });
  });

  group('filterByCategory pure function', () {
    test('null category returns all products', () {
      expect(filterByCategory(_products, null), equals(_products));
    });

    test('filters to specific category', () {
      final result = filterByCategory(_products, 'Electronics');
      expect(result, containsAll([_p1, _p3]));
      expect(result, isNot(contains(_p2)));
    });
  });

  group('sortProducts pure function', () {
    test('nameAsc sorts alphabetically', () {
      final result = sortProducts(_products, SortOption.nameAsc);
      expect(result.map((p) => p.name).toList(),
          ['Alpha Widget', 'Beta Gadget', 'Gamma Device']);
    });

    test('priceDsc sorts by price descending', () {
      final result = sortProducts(_products, SortOption.priceDsc);
      expect(result.first.id, '3'); // 150 → highest
      expect(result.last.id, '2'); // 25  → lowest
    });

    test('ratingDsc puts highest-rated first', () {
      final result = sortProducts(_products, SortOption.ratingDsc);
      expect(result.first.id, '2'); // rating 4.8 → highest
    });

    test('does NOT mutate the input list', () {
      final original = List<Product>.from(_products);
      sortProducts(_products, SortOption.priceDsc);
      // If sort mutated in-place, _products would be reordered here.
      expect(_products, equals(original));
    });
  });

  // ─── CatalogState derived getters ─────────────────────────────────────────

  group('CatalogState filteredProducts', () {
    test('applies search + category + sort in one pipeline', () {
      final state = _stateWith(_products).copyWith(
        searchQuery: 'device',
        selectedCategory: 'Electronics',
      );
      // Only _p3 matches both "Electronics" AND "device"
      expect(state.filteredProducts, [_p3]);
    });

    test('empty search re-shows all products', () {
      final state = _stateWith(_products)
          .copyWith(searchQuery: 'alpha')
          .copyWith(searchQuery: '');
      expect(state.filteredProducts.length, 3);
    });
  });

  group('CatalogState cartTotal', () {
    test('sums price times quantity correctly', () {
      final state = _stateWith(_products).copyWith(
        cartQuantities: {'1': 2, '2': 1}, // 2×50 + 1×25 = 125
      );
      expect(state.cartTotal, closeTo(125.0, 0.01));
    });

    test('reflects local price edits immediately — OOP version cannot do this', () {
      // Add p1 to cart, then locally edit its price.
      // cartTotal must reflect the NEW price with zero manual update.
      final withCart = _stateWith(_products).copyWith(cartQuantities: {'1': 1});
      expect(withCart.cartTotal, closeTo(50.0, 0.01));

      final withEdit = withCart.copyWith(
        pendingEdits: {'1': _p1.copyWith(price: 99.99)},
      );
      // cartTotal re-derives from effectiveProducts — always correct.
      expect(withEdit.cartTotal, closeTo(99.99, 0.01));
      // Original product is UNTOUCHED.
      expect(withEdit.allProducts.first.price, 50.0);
    });

    test('returns 0 for empty cart', () {
      expect(_stateWith(_products).cartTotal, 0.0);
    });
  });

  // ─── Undo proves it works for ALL operations ───────────────────────────────

  group('CatalogState undo via history', () {
    test('undo restores state before favorite toggle', () {
      final initial = _stateWith(_products);
      // Simulate what CatalogCubit.toggleFavorite does:
      final afterToggle = initial
          .copyWith(history: [...initial.history, initial])
          .copyWith(favoriteIds: {'1'});

      expect(afterToggle.favoriteIds, contains('1'));
      // Undo = pop last history entry
      final undone = afterToggle.history.last;
      expect(undone.favoriteIds, isEmpty);
    });

    test('undo works for cart changes too — OOP version has no cart undo', () {
      final initial = _stateWith(_products);
      final afterAdd = initial
          .copyWith(history: [...initial.history, initial])
          .copyWith(cartQuantities: {'1': 1});

      expect(afterAdd.cartTotal, closeTo(50.0, 0.01));
      final undone = afterAdd.history.last;
      expect(undone.cartTotal, 0.0);
    });

    test('multiple undo steps traverse history in order', () {
      var state = _stateWith(_products);
      // Step 1: add p1 to favourites
      state = state
          .copyWith(history: [...state.history, state])
          .copyWith(favoriteIds: {'1'});
      // Step 2: add p2 to cart
      state = state
          .copyWith(history: [...state.history, state])
          .copyWith(cartQuantities: {'2': 1});

      expect(state.favoriteIds, contains('1'));
      expect(state.cartQuantities, contains('2'));

      // Undo step 2
      state = state.history.last;
      expect(state.cartQuantities, isEmpty);
      expect(state.favoriteIds, contains('1')); // step 1 still in effect

      // Undo step 1
      state = state.history.last;
      expect(state.favoriteIds, isEmpty);
    });
  });

  // ─── Immutability guarantee ────────────────────────────────────────────────

  group('CatalogState immutability', () {
    test('copyWith does not mutate the original', () {
      final original = _stateWith(_products);
      original.copyWith(searchQuery: 'new query', nextPage: 5);

      expect(original.searchQuery, '');
      expect(original.nextPage, 1); // default nextPage is 1
    });

    test('pendingEdits overlay does not touch allProducts', () {
      final state = _stateWith(_products).copyWith(
        pendingEdits: {'1': _p1.copyWith(price: 999.0)},
      );
      // effectiveProducts shows the edited price
      expect(state.effectiveProducts.first.price, 999.0);
      // allProducts still has the original
      expect(state.allProducts.first.price, 50.0);
    });
  });
}
