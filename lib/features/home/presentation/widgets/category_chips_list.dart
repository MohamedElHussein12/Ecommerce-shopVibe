import 'package:material_ui/material_ui.dart';

import '../../data/models/category_model.dart';

/// Horizontal scrollable category filter chips.
class CategoryChipsList extends StatelessWidget {
  const CategoryChipsList({
    super.key,
    required this.categories,
    required this.selectedSlug,
    required this.onSelected,
  });

  final List<CategoryModel> categories;
  final String? selectedSlug;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            final isSelected = selectedSlug == null;
            return ChoiceChip(
              label: const Text('All'),
              selected: isSelected,
              showCheckmark: false,
              onSelected: (_) => onSelected(null),
              labelStyle: TextStyle(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? Colors.white
                    : theme.colorScheme.onSurface,
              ),
              selectedColor: theme.colorScheme.primary,
            );
          }

          final category = categories[index - 1];
          final isSelected = selectedSlug == category.slug;
          return ChoiceChip(
            label: Text(category.name),
            selected: isSelected,
            showCheckmark: false,
            onSelected: (_) => onSelected(category.slug),
            labelStyle: TextStyle(
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color:
                  isSelected ? Colors.white : theme.colorScheme.onSurface,
            ),
            selectedColor: theme.colorScheme.primary,
          );
        },
      ),
    );
  }
}
