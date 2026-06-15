import 'package:flutter/material.dart';
import 'package:functional_programming/fp/domain/product.dart';
import 'package:functional_programming/shared/mock_data.dart';

class FilterBarFp extends StatelessWidget {
  const FilterBarFp({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  final String? selectedCategory;
  final ValueChanged<String?> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          _Chip(
            label: 'All',
            selected: selectedCategory == null,
            onTap: () => onCategorySelected(null),
          ),
          for (final cat in kCategories)
            _Chip(
              label: cat,
              selected: selectedCategory == cat,
              onTap: () => onCategorySelected(cat),
            ),
        ],
      ),
    );
  }
}

class SortBarFp extends StatelessWidget {
  const SortBarFp({
    super.key,
    required this.current,
    required this.onSortSelected,
  });

  final SortOption current;
  final ValueChanged<SortOption> onSortSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          for (final opt in SortOption.values)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(opt.label, style: const TextStyle(fontSize: 11)),
                selected: current == opt,
                onSelected: (_) => onSortSelected(opt),
                selectedColor: const Color(0xFF1565C0).withValues(alpha: 0.2),
              ),
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap});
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
        selectedColor: const Color(0xFF1565C0).withValues(alpha: 0.2),
      ),
    );
  }
}
