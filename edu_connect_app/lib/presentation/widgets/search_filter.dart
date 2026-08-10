import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Champ de recherche réutilisable — icône loupe + bouton clear.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.onChanged,
    this.hint = 'Rechercher…',
    this.value,
  });

  final ValueChanged<String> onChanged;
  final String hint;
  final String? value;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      controller: value != null ? TextEditingController(text: value) : null,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
        suffixIcon: value != null
            ? IconButton(
                icon: const Icon(Icons.clear_rounded),
                onPressed: () => onChanged(''),
              )
            : null,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 12),
      ),
      style: AppTypography.bodyMedium,
    );
  }
}

/// Chip de filtre — utilisé dans les barres de filtrage par matière / statut.
class FilterChipGroup<T> extends StatelessWidget {
  const FilterChipGroup({
    super.key,
    required this.options,
    required this.labelOf,
    required this.selected,
    required this.onSelected,
  });

  final List<T> options;
  final String Function(T) labelOf;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: options.map((opt) {
          final isSelected = opt == selected;
          return Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: ChoiceChip(
              label: Text(labelOf(opt)),
              selected: isSelected,
              onSelected: (_) => onSelected(opt),
              labelStyle: AppTypography.labelMedium.copyWith(
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
              ),
              selectedColor: AppColors.primarySurface,
              backgroundColor: AppColors.surfaceAlt,
              side: BorderSide(
                color: isSelected
                    ? AppColors.primary.withValues(alpha: 0.3)
                    : AppColors.border,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}