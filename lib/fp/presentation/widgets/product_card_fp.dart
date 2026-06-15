import 'package:flutter/material.dart';
import 'package:functional_programming/fp/domain/product.dart';
import 'package:functional_programming/fp/presentation/widgets/cart_and_favorite_controls_fp.dart';
import 'package:functional_programming/fp/presentation/widgets/product_icon_fp.dart';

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
              ProductIconFp(category: product.category),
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
                        style:
                            const TextStyle(fontSize: 11, color: Colors.grey)),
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
              CartAndFavoriteControlsFp(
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
