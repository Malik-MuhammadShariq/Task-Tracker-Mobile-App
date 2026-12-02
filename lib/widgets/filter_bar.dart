import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../utils/constants.dart';

/// Horizontally scrolling status filter chips shared by both dashboards.
/// A null [selected] value means "All".
class FilterBar extends StatelessWidget {
  final TaskStatus? selected;
  final ValueChanged<TaskStatus?> onSelect;

  const FilterBar({super.key, required this.selected, required this.onSelect});

  static const Map<String, TaskStatus?> _filters = {
    'All': null,
    'Pending': TaskStatus.pending,
    'In Progress': TaskStatus.inProgress,
    'Completed': TaskStatus.completed,
  };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final entry = _filters.entries.elementAt(i);
          final isSelected = selected == entry.value;
          return GestureDetector(
            onTap: () => onSelect(entry.value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color:
                      isSelected ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Text(
                entry.key,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppColors.textMuted,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
