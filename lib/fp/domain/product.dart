// ═══════════════════════════════════════════════════════════════════════════════
// FP Domain Entity: Product
//
// IMMUTABLE. Every field is final. Changing any field returns a new instance
// via copyWith — the original is never touched.
//
// Extends Equatable so that state comparison is value-based, not reference-based.
// This is what lets BlocBuilder decide whether to rebuild.
// ═══════════════════════════════════════════════════════════════════════════════

import 'package:equatable/equatable.dart';
import 'package:functional_programming/shared/mock_data.dart';

enum SortOption { nameAsc, nameDsc, priceAsc, priceDsc, ratingDsc }

extension SortOptionLabel on SortOption {
  String get label => switch (this) {
        SortOption.nameAsc => 'Name A→Z',
        SortOption.nameDsc => 'Name Z→A',
        SortOption.priceAsc => 'Price ↑',
        SortOption.priceDsc => 'Price ↓',
        SortOption.ratingDsc => 'Top Rated',
      };
}

class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.rating,
    required this.reviewCount,
    required this.description,
    this.isFeatured = false,
  });

  final String id;
  final String name;
  final String category;
  final double price;
  final double rating;
  final int reviewCount;
  final String description;
  final bool isFeatured;

  Product copyWith({
    String? id,
    String? name,
    String? category,
    double? price,
    double? rating,
    int? reviewCount,
    String? description,
    bool? isFeatured,
  }) =>
      Product(
        id: id ?? this.id,
        name: name ?? this.name,
        category: category ?? this.category,
        price: price ?? this.price,
        rating: rating ?? this.rating,
        reviewCount: reviewCount ?? this.reviewCount,
        description: description ?? this.description,
        isFeatured: isFeatured ?? this.isFeatured,
      );

  @override
  List<Object?> get props =>
      [id, name, category, price, rating, reviewCount, description, isFeatured];
}

// Maps the MockProduct from the shared layer to our domain entity.
Product productFromMock(MockProduct m) => Product(
      id: m.id,
      name: m.name,
      category: m.category,
      price: m.price,
      rating: m.rating,
      reviewCount: m.reviewCount,
      description: m.description,
      isFeatured: m.isFeatured,
    );
