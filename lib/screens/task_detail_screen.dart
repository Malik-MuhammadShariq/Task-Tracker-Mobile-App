import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../providers/task_provider.dart';
import '../utils/constants.dart';
import '../utils/dialogs.dart';
import '../widgets/status_chip.dart';
import '../widgets/success_overlay.dart';

/// Full task view with an animated progress bar and quick status updates.
/// Completing a task triggers the Lottie success overlay.
class TaskDetailScreen extends StatelessWidget {
  final String taskId;

  const TaskDetailScreen({super.key, required this.taskId});

  Future<void> _changeStatus(
    BuildContext context,
    TaskProvider tp,
    TaskModel task,
    TaskStatus status,
  ) async {
    if (task.status == status) return;
    await tp.updateStatus(task.id, status);
    if (status == TaskStatus.completed && context.mounted) {
      showSuccessOverlay(context);
    }
  }

  Future<void> _confirmDelete(
      BuildContext context, TaskProvider tp, TaskModel task) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete task?',
      message: '"${task.title}" will be permanently removed.',
      confirmLabel: 'Delete',
    );
    if (!ok || !context.mounted) return;
    await tp.deleteTask(task.id);
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<TaskProvider>();
    final task = tp.tasks.where((t) => t.id == taskId).firstOrNull;

    if (task == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(),
        body: const Center(child: Text('This task is no longer available.')),
      );
    }

    final color = statusColor(task.status);
    final dueText = task.dueDate == null
        ? 'No due date'
        : DateFormat('EEE, MMM d, yyyy').format(task.dueDate!);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Delete task',
            onPressed: () => _confirmDelete(context, tp, task),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        children: [
          // ── Header card ──────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE4EEF8)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusChip(status: task.status),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.event_rounded,
                              size: 13, color: AppColors.primary),
                          const SizedBox(width: 5),
                          Text(
                            dueText,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  task.title,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                    height: 1.3,
                  ),
                ),
                if (task.description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    task.description,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textMuted,
                      height: 1.55,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                const Divider(height: 1, color: Color(0xFFE4EEF8)),
                const SizedBox(height: 14),
                _MetaRow(
                  icon: Icons.person_outline_rounded,
                  label: 'Assigned to',
                  value: task.assignedToName.isEmpty ? '—' : task.assignedToName,
                ),
                _MetaRow(
                  icon: Icons.supervisor_account_outlined,
                  label: 'Assigned by',
                  value: task.assignedBy.isEmpty ? '—' : task.assignedBy,
                ),
                _MetaRow(
                  icon: Icons.access_time_rounded,
                  label: 'Created',
                  value: DateFormat('MMM d, yyyy • h:mm a').format(task.createdAt),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 420.ms).slideY(
              begin: 0.2, end: 0, duration: 420.ms, curve: Curves.easeOutCubic),

          const SizedBox(height: 16),

          // ── Progress card ────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE4EEF8)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Progress',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark),
                ),
                const SizedBox(height: 14),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: task.progress),
                  duration: 800.ms,
                  curve: Curves.easeOutCubic,
                  builder: (context, v, _) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Stack(
                          children: [
                            Container(height: 10, color: AppColors.secondary),
                            FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: v.clamp(0.0, 1.0),
                              child: Container(
                                height: 10,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.primary,
                                      AppColors.primaryDark
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            '${(v * 100).round()}%',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            task.status.label,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 420.ms, delay: 120.ms).slideY(
              begin: 0.2, end: 0, duration: 420.ms, delay: 120.ms),

          const SizedBox(height: 22),

          // ── Status updater ───────────────────────────────────────────
          const Text(
            'Update Status',
            style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textDark),
          ).animate().fadeIn(duration: 400.ms, delay: 180.ms),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final (i, s) in TaskStatus.values.indexed)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
                    child: _StatusButton(
                      status: s,
                      selected: task.status == s,
                      onTap: () => _changeStatus(context, tp, task, s),
                    ),
                  ),
                ),
            ],
          ).animate().fadeIn(duration: 400.ms, delay: 240.ms).slideY(
              begin: 0.2, end: 0, duration: 400.ms, delay: 240.ms),
        ],
      ),
    );
  }
}

/// One tappable status option with press-scale + animated selection.
class _StatusButton extends StatefulWidget {
  final TaskStatus status;
  final bool selected;
  final VoidCallback onTap;

  const _StatusButton({
    required this.status,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_StatusButton> createState() => _StatusButtonState();
}

class _StatusButtonState extends State<_StatusButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(widget.status);
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1,
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: widget.selected ? color : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.selected ? color : AppColors.border,
              width: widget.selected ? 1.6 : 1,
            ),
            boxShadow: widget.selected
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Column(
            children: [
              Icon(statusIcon(widget.status),
                  size: 20, color: widget.selected ? Colors.white : color),
              const SizedBox(height: 5),
              Text(
                widget.status.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: widget.selected ? Colors.white : AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(label,
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
