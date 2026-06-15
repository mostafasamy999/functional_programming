// Shared mock product data used by both OOP and FP versions.
// Simulates a network response with a deliberate 800ms delay.

class MockProduct {
  final String id;
  final String name;
  final String category;
  double price; // mutable — OOP version mutates this directly
  final double rating;
  final int reviewCount;
  final String description;
  bool isFeatured;

  MockProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.rating,
    required this.reviewCount,
    required this.description,
    this.isFeatured = false,
  });

  MockProduct copyWith({
    String? id,
    String? name,
    String? category,
    double? price,
    double? rating,
    int? reviewCount,
    String? description,
    bool? isFeatured,
  }) =>
      MockProduct(
        id: id ?? this.id,
        name: name ?? this.name,
        category: category ?? this.category,
        price: price ?? this.price,
        rating: rating ?? this.rating,
        reviewCount: reviewCount ?? this.reviewCount,
        description: description ?? this.description,
        isFeatured: isFeatured ?? this.isFeatured,
      );
}

List<MockProduct> buildMockProducts() => [
      MockProduct(id: 'p01', name: 'Wireless Headphones Pro', category: 'Electronics', price: 299.99, rating: 4.5, reviewCount: 1240, description: 'Premium ANC with 40-hour battery life.', isFeatured: true),
      MockProduct(id: 'p02', name: 'Mechanical Keyboard TKL', category: 'Electronics', price: 149.99, rating: 4.7, reviewCount: 870, description: 'Compact tenkeyless layout with tactile switches.'),
      MockProduct(id: 'p03', name: '4K USB-C Monitor 27"', category: 'Electronics', price: 549.00, rating: 4.3, reviewCount: 430, description: 'Color-accurate IPS panel for creative work.', isFeatured: true),
      MockProduct(id: 'p04', name: 'Smart Watch Series X', category: 'Electronics', price: 399.95, rating: 4.6, reviewCount: 2100, description: 'Health tracking with always-on display.'),
      MockProduct(id: 'p05', name: 'Portable SSD 2TB', category: 'Electronics', price: 109.99, rating: 4.8, reviewCount: 3400, description: 'USB 3.2 Gen 2 with rugged aluminium casing.'),
      MockProduct(id: 'p06', name: 'Noise-Isolating Earbuds', category: 'Electronics', price: 79.99, rating: 4.1, reviewCount: 650, description: 'Balanced sound with passive noise isolation.'),
      MockProduct(id: 'p07', name: 'Laptop Stand Aluminium', category: 'Accessories', price: 49.99, rating: 4.4, reviewCount: 920, description: 'Ergonomic height-adjustable laptop riser.'),
      MockProduct(id: 'p08', name: 'Desk Cable Organiser', category: 'Accessories', price: 14.99, rating: 3.9, reviewCount: 1580, description: 'Silicone clips that keep wires tidy.'),
      MockProduct(id: 'p09', name: 'USB-C Hub 10-in-1', category: 'Accessories', price: 69.99, rating: 4.5, reviewCount: 760, description: 'HDMI 4K, SD card, Ethernet, and 4× USB-A.'),
      MockProduct(id: 'p10', name: 'Webcam 4K 60fps', category: 'Electronics', price: 199.99, rating: 4.4, reviewCount: 380, description: 'Auto-focus, dual stereo mics.'),
      MockProduct(id: 'p11', name: 'Ergonomic Mouse Vertical', category: 'Accessories', price: 59.99, rating: 4.2, reviewCount: 1120, description: 'Reduces wrist strain during long sessions.'),
      MockProduct(id: 'p12', name: 'Blue Light Glasses', category: 'Accessories', price: 29.99, rating: 3.8, reviewCount: 2200, description: 'Non-prescription lenses for screen use.'),
      MockProduct(id: 'p13', name: 'Standing Desk Converter', category: 'Furniture', price: 189.00, rating: 4.0, reviewCount: 540, description: 'Raises your monitor and keyboard instantly.', isFeatured: true),
      MockProduct(id: 'p14', name: 'Mesh Office Chair', category: 'Furniture', price: 349.99, rating: 4.6, reviewCount: 890, description: 'Lumbar support with adjustable armrests.'),
      MockProduct(id: 'p15', name: 'Acoustic Foam Panels (12-pack)', category: 'Furniture', price: 39.99, rating: 4.1, reviewCount: 310, description: 'Reduce echo in home offices and studios.'),
      MockProduct(id: 'p16', name: 'LED Desk Lamp', category: 'Furniture', price: 55.00, rating: 4.3, reviewCount: 670, description: 'Adjustable colour temp with wireless charging base.'),
      MockProduct(id: 'p17', name: 'Whiteboard Magnetic 60×90', category: 'Furniture', price: 75.00, rating: 4.0, reviewCount: 240, description: 'Dry-erase surface with marker tray.'),
      MockProduct(id: 'p18', name: 'Python Crash Course (3rd ed.)', category: 'Books', price: 35.99, rating: 4.8, reviewCount: 5600, description: 'Hands-on introduction for complete beginners.', isFeatured: true),
      MockProduct(id: 'p19', name: 'Clean Code', category: 'Books', price: 42.00, rating: 4.7, reviewCount: 8900, description: "Uncle Bob's classic on readable software craft."),
      MockProduct(id: 'p20', name: 'Designing Data-Intensive Apps', category: 'Books', price: 55.00, rating: 4.9, reviewCount: 7200, description: 'Deep-dive into distributed systems architecture.', isFeatured: true),
      MockProduct(id: 'p21', name: 'The Pragmatic Programmer', category: 'Books', price: 49.99, rating: 4.7, reviewCount: 6100, description: 'Timeless advice for professional software developers.'),
      MockProduct(id: 'p22', name: 'Atomic Habits', category: 'Books', price: 18.99, rating: 4.8, reviewCount: 12000, description: 'Build and break habits with small, consistent changes.'),
      MockProduct(id: 'p23', name: 'Rubber Duck Debugger (Pro)', category: 'Accessories', price: 9.99, rating: 5.0, reviewCount: 42, description: 'Listens patiently. Never judges. Solves everything.'),
      MockProduct(id: 'p24', name: 'Coffee Mug "null.safety"', category: 'Accessories', price: 19.99, rating: 4.9, reviewCount: 333, description: 'Holds 350ml of liquid motivation.'),
    ];

// ─── Pagination response ──────────────────────────────────────────────────────

class PageResult {
  const PageResult({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.hasNextPage,
  });

  final List<MockProduct> items;
  final int page;
  final int totalPages;
  final bool hasNextPage;
}

// ─── Simulated API calls ──────────────────────────────────────────────────────

const int kServerPageSize = 8;

// Used by the OOP version — returns all products at once.
Future<List<MockProduct>> fetchProducts({bool shouldFail = false}) async {
  await Future.delayed(const Duration(seconds: 3));
  if (shouldFail) throw Exception('Network error: failed to load products.');
  return buildMockProducts();
}

// Used by the FP version — real server-side pagination.
// page is 1-based. Throws on network error.
Future<PageResult> fetchProductPage({
  required int page,
  bool shouldFail = false,
}) async {
  // Initial page feels slower (skeleton screen); subsequent pages are quick.
  final delay = page == 1
      ? const Duration(seconds: 3)
      : const Duration(milliseconds: 1200);
  await Future.delayed(delay);

  if (shouldFail) throw Exception('Network error: could not load page $page.');

  final all = buildMockProducts();
  final totalPages = (all.length / kServerPageSize).ceil();
  final start = (page - 1) * kServerPageSize;

  if (start >= all.length) {
    return PageResult(
      items: const [],
      page: page,
      totalPages: totalPages,
      hasNextPage: false,
    );
  }

  final end = (start + kServerPageSize).clamp(0, all.length);
  return PageResult(
    items: all.sublist(start, end),
    page: page,
    totalPages: totalPages,
    hasNextPage: end < all.length,
  );
}

const List<String> kCategories = [
  'Electronics',
  'Accessories',
  'Furniture',
  'Books',
];
