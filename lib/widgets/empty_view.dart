import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../utils/constants.dart';

/// Friendly empty state shown when a task list has no items.
class EmptyView extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const EmptyView({
    super.key,
    this.title = 'No tasks yet',
    this.subtitle = 'Tap the button below to add your first task.',
    this.icon = Icons.task_alt_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: const BoxDecoration(
            color: AppColors.secondary,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 46, color: AppColors.primary),
        )
            .animate()
            .fadeIn(duration: 500.ms)
            .slideY(begin: 0.25, end: 0, duration: 500.ms, curve: Curves.easeOutCubic),
        const SizedBox(height: 18),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ).animate().fadeIn(duration: 400.ms, delay: 120.ms),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
        ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
      ],
    );
  }
}
