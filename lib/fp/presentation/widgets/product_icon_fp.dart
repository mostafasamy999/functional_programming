import 'package:flutter/material.dart';

class ProductIconFp extends StatelessWidget {
  const ProductIconFp({super.key, required this.category});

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
