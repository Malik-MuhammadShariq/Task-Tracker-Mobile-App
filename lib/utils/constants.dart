import 'package:flutter/material.dart';

import '../models/task_model.dart';

/// Central color palette for the whole app.
/// Primary: #1E88E5 | Secondary: #E3F2FD (as per the design spec).
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF1E88E5);
  static const Color primaryDark = Color(0xFF1565C0);
  static const Color secondary = Color(0xFFE3F2FD);

  static const Color background = Color(0xFFF5F9FF);
  static const Color success = Color(0xFF43A047);
  static const Color warning = Color(0xFFFFA726);
  static const Color danger = Color(0xFFEF5350);

  static const Color textDark = Color(0xFF0D253F);
  static const Color textMuted = Color(0xFF6B7A90);

  static const Color border = Color(0xFFD6E4F0);
}

/// Resolves the accent color for a task status.
Color statusColor(TaskStatus status) => switch (status) {
      TaskStatus.pending => AppColors.warning,
      TaskStatus.inProgress => AppColors.primary,
      TaskStatus.completed => AppColors.success,
    };

/// Resolves the icon for a task status.
IconData statusIcon(TaskStatus status) => switch (status) {
      TaskStatus.pending => Icons.schedule_rounded,
      TaskStatus.inProgress => Icons.pending_actions_rounded,
      TaskStatus.completed => Icons.check_circle_rounded,
    };
