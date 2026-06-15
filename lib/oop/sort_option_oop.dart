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
