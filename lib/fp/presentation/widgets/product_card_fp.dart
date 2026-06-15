import 'package:flutter/material.dart';
import 'package:functional_programming/fp/domain/product.dart';

class ProductCardFp extends StatelessWidget {
  const ProductCardFp({
    super.key,
    required this.product,
    required this.isSelected,
    required this.isFavorite,
    required this.cartQty,
    required this.isSelectionMode,
    required this.hasPendingEdit,
    required this.onTap,
    required this.onLongPress,
    required this.onFavorite,
    required this.onAddToCart,
    required this.onRemoveFromCart,
  });

  final Product product;
  final bool isSelected;
  final bool isFavorite;
  final int cartQty;
  final bool isSelectionMode;
  final bool hasPendingEdit;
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
            ? const BorderSide(color: Color(0xFF1565C0), width: 2)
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
                    color: isSelected ? const Color(0xFF1565C0) : Colors.grey,
                  ),
                ),
              _ProductIcon(category: product.category),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            product.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ),
                        if (hasPendingEdit)
                          const Tooltip(
                            message: 'Local edit pending',
                            child: Icon(Icons.edit_note,
                                size: 14, color: Colors.orange),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(product.category,
                        style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 13, color: Colors.amber),
                        Text(' ${product.rating}',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey)),
                        const Spacer(),
                        Text('\$${product.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Color(0xFF1565C0))),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _CartAndFavoriteControls(
                isFavorite: isFavorite,
                cartQty: cartQty,
                onFavorite: onFavorite,
                onAddToCart: onAddToCart,
                onRemoveFromCart: onRemoveFromCart,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductIcon extends StatelessWidget {
  const _ProductIcon({required this.category});
  final String category;

  @override
  Widget build(BuildContext context) {
    final color = _color(category);
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(_icon(category), color: color, size: 28),
    );
  }

  Color _color(String cat) => switch (cat) {
        'Electronics' => Colors.blue,
        'Accessories' => Colors.green,
        'Furniture' => Colors.orange,
        'Books' => Colors.purple,
        _ => Colors.grey,
      };

  IconData _icon(String cat) => switch (cat) {
        'Electronics' => Icons.devices,
        'Accessories' => Icons.cable,
        'Furniture' => Icons.chair,
        'Books' => Icons.menu_book,
        _ => Icons.inventory_2,
      };
}

class _CartAndFavoriteControls extends StatelessWidget {
  const _CartAndFavoriteControls({
    required this.isFavorite,
    required this.cartQty,
    required this.onFavorite,
    required this.onAddToCart,
    required this.onRemoveFromCart,
  });

  final bool isFavorite;
  final int cartQty;
  final VoidCallback onFavorite;
  final VoidCallback onAddToCart;
  final VoidCallback onRemoveFromCart;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        IconButton(
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? Colors.red : Colors.grey,
            size: 20,
          ),
          onPressed: onFavorite,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        const SizedBox(height: 4),
        if (cartQty == 0)
          IconButton(
            icon: const Icon(Icons.add_shopping_cart,
                size: 20, color: Color(0xFF1565C0)),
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
                child: Text('$cartQty',
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              GestureDetector(
                onTap: onAddToCart,
                child: const Icon(Icons.add_circle,
                    size: 18, color: Color(0xFF1565C0)),
              ),
            ],
          ),
      ],
    );
  }
}
