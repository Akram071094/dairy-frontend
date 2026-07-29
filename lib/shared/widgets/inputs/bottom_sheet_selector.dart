import 'package:flutter/material.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';

class BottomSheetSelector<T> extends StatelessWidget {
  final T? value;
  final String hint;
  final List<T> items;
  final String Function(T) labelBuilder;
  final void Function(T?) onChanged;
  final Future<T?> Function(String)? onCreateNew;

  const BottomSheetSelector({
    super.key,
    required this.value,
    required this.hint,
    required this.items,
    required this.labelBuilder,
    required this.onChanged,
    this.onCreateNew,
  });

  @override
  Widget build(BuildContext context) {
    // The current selected label
    final selectedLabel = value != null ? labelBuilder(value as T) : hint;
    
    // Determine the colors based on whether a value is selected
    final textColor = value != null ? Colors.white : const Color(0xFF5A6F62);

    return InkWell(
      onTap: () => _showBottomSheet(context),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 56, // Match typical input height
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF131A17),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF1A241F)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                selectedLabel,
                style: TextStyle(color: textColor, fontSize: 15),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.arrow_drop_down, color: Color(0xFF8A9A92)),
          ],
        ),
      ),
    );
  }

  void _showBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext ctx) {
        return _SelectorSheet<T>(
          items: items,
          labelBuilder: labelBuilder,
          initialValue: value,
          onCreateNew: onCreateNew,
          onSelected: (val) {
            Navigator.of(ctx).pop();
            onChanged(val);
          },
        );
      },
    );
  }
}

class _SelectorSheet<T> extends StatefulWidget {
  final List<T> items;
  final String Function(T) labelBuilder;
  final T? initialValue;
  final void Function(T?) onSelected;
  final Future<T?> Function(String)? onCreateNew;

  const _SelectorSheet({
    required this.items,
    required this.labelBuilder,
    this.initialValue,
    required this.onSelected,
    this.onCreateNew,
  });

  @override
  State<_SelectorSheet<T>> createState() => _SelectorSheetState<T>();
}

class _SelectorSheetState<T> extends State<_SelectorSheet<T>> {
  late List<T> _filteredItems;
  final TextEditingController _searchController = TextEditingController();
  bool _isCreating = false;

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredItems = widget.items.where((item) {
        return widget.labelBuilder(item).toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool showSearch = widget.items.length > 8;

    return Material(
      color: AppColors.surfaceDark,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 16),
            height: 4,
            width: 40,
            decoration: BoxDecoration(
              color: AppColors.textSecondary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          if (showSearch)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search...',
                  hintStyle: const TextStyle(color: AppColors.textSecondary),
                  prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                  filled: true,
                  fillColor: const Color(0xFF131A17),
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

          if (!showSearch) const SizedBox(height: 8),

          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _filteredItems.length + (_shouldShowCreateNew() ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _filteredItems.length) {
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                    leading: _isCreating 
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
                        : const Icon(Icons.add, color: AppColors.primary),
                    title: Text(
                      'Add "${_searchController.text}"',
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                    ),
                    onTap: _isCreating ? null : () async {
                      setState(() => _isCreating = true);
                      final newItem = await widget.onCreateNew!(_searchController.text);
                      if (mounted) {
                        setState(() => _isCreating = false);
                        if (newItem != null) {
                          widget.onSelected(newItem);
                        }
                      }
                    },
                  );
                }

                final item = _filteredItems[index];
                final isSelected = item == widget.initialValue;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                  title: Text(
                    widget.labelBuilder(item),
                    style: TextStyle(
                      color: isSelected ? AppColors.primary : Colors.white,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () => widget.onSelected(item),
                );
              },
            ),
          ),
          // Bottom padding for safe area
          SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
        ],
      ),
      ),
    );
  }

  bool _shouldShowCreateNew() {
    if (widget.onCreateNew == null || _searchController.text.trim().isEmpty) return false;
    final query = _searchController.text.trim().toLowerCase();
    // Don't show if exact match already exists
    return !widget.items.any((item) => widget.labelBuilder(item).toLowerCase() == query);
  }
}
