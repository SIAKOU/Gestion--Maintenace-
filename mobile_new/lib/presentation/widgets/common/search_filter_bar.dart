// lib/presentation/widgets/common/search_filter_bar.dart
import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/colors.dart';
import '../../../theme/text_styles.dart';

class SearchFilterBar extends StatefulWidget {
  final Function(String) onSearchChanged;
  final Function(String) onFilterChanged;
  final List<Map<String, String>> filterOptions;
  final String initialFilter;
  final String? searchHint;

  const SearchFilterBar({
    super.key,
    required this.onSearchChanged,
    required this.onFilterChanged,
    required this.filterOptions,
    required this.initialFilter,
    this.searchHint,
  });

  @override
  State<SearchFilterBar> createState() => _SearchFilterBarState();
}

class _SearchFilterBarState extends State<SearchFilterBar> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = '';

  @override
  void initState() {
    super.initState();
    _selectedFilter = widget.initialFilter;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    widget.onSearchChanged(query);
  }

  void _onFilterChanged(String filter) {
    setState(() {
      _selectedFilter = filter;
    });
    widget.onFilterChanged(filter);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMedium),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(
            color: AppColors.gray200,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Barre de recherche
          TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: widget.searchHint ?? 'Rechercher...',
              prefixIcon: const Icon(Icons.search, size: 20),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              border: const OutlineInputBorder(
                borderRadius: AppTheme.borderRadiusMedium,
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: AppColors.gray100,
            ),
          ),
          const SizedBox(height: 12),
          // Filtres
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: widget.filterOptions.map((option) {
                final value = option['value']!;
                final label = option['label']!;
                final isSelected = _selectedFilter == value;
                
                return Container(
                  margin: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(
                      label,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: isSelected ? AppColors.onPrimary : AppColors.gray600,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (_) => _onFilterChanged(value),
                    backgroundColor: AppColors.gray100,
                    selectedColor: AppColors.primary,
                    checkmarkColor: AppColors.onPrimary,
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppTheme.borderRadiusSmall,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
