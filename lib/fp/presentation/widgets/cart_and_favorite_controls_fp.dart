import 'package:flutter/material.dart';

class CartAndFavoriteControlsFp extends StatelessWidget {
  const CartAndFavoriteControlsFp({
    super.key,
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
                child: const Icon(Icons.remove_circle,
                    size: 18, color: Colors.grey),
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
