import 'package:flutter/material.dart';

class CategoryChipOop extends StatelessWidget {
  const CategoryChipOop({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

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
