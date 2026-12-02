import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../utils/constants.dart';
import '../utils/dialogs.dart';
import '../utils/page_transitions.dart';
import '../widgets/animated_fab.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/filter_bar.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/stats_card.dart';
import '../widgets/task_card.dart';
import 'add_edit_task_screen.dart';
import 'task_detail_screen.dart';

/// Admin home: performance dashboard (stats + overall progress), status
/// and intern filters, and the live list of every intern's tasks.
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  TaskStatus? _filter;
  String? _internFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _subscribe());
  }

  void _subscribe() {
    if (!mounted) return;
    context.read<TaskProvider>().subscribeToAllTasks();
  }

  @override
  void dispose() {
    context.read<TaskProvider>().unsubscribe();
    super.dispose();
  }

  Future<void> _refresh() async {
    _subscribe();
    await Future<void>.delayed(const Duration(milliseconds: 700));
  }

  Future<void> _logout() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Log out?',
      message: 'You will be returned to the sign-in screen.',
      confirmLabel: 'Log out',
    );
    if (ok && mounted) context.read<AuthProvider>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final tp = context.watch<TaskProvider>();
    final user = auth.user;
    if (user == null) return const SizedBox.shrink();

    final all = tp.tasks;

    // Unique intern names present in the current task list.
    final internNames = <String, String>{};
    for (final t in all) {
      internNames.putIfAbsent(t.assignedTo, () => t.assignedToName);
    }

    final filtered = all
        .where((t) =>
            (_filter == null || t.status == _filter) &&
            (_internFilter == null || t.assignedTo == _internFilter))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Admin Dashboard',
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textDark),
            ),
            const Text(
              'Real-time intern performance',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Log out',
            onPressed: _logout,
          ),
          const SizedBox(width: 6),
        ],
      ),
      floatingActionButton: AnimatedFAB(
        label: 'Assign Task',
        icon: Icons.add_task_rounded,
        onPressed: () => Navigator.of(context).push<bool>(
          AppRoutes.slideFromRight<bool>(const AddEditTaskScreen(isAdmin: true)),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ── Stats grid ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: StatsCard(
                          label: 'Total Tasks',
                          value: tp.total,
                          icon: Icons.format_list_bulleted_rounded,
                          color: AppColors.primaryDark,
                        ).animate().fadeIn(duration: 400.ms, delay: 60.ms).slideY(
                            begin: 0.25, end: 0, duration: 400.ms, delay: 60.ms),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatsCard(
                          label: 'Completed',
                          value: tp.completed,
                          icon: Icons.check_circle_outline_rounded,
                          color: AppColors.success,
                        ).animate().fadeIn(duration: 400.ms, delay: 120.ms).slideY(
                            begin: 0.25, end: 0, duration: 400.ms, delay: 120.ms),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: StatsCard(
                          label: 'In Progress',
                          value: tp.inProgress,
                          icon: Icons.pending_actions_rounded,
                          color: AppColors.primary,
                        ).animate().fadeIn(duration: 400.ms, delay: 180.ms).slideY(
                            begin: 0.25, end: 0, duration: 400.ms, delay: 180.ms),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatsCard(
                          label: 'Pending',
                          value: tp.pending,
                          icon: Icons.schedule_rounded,
                          color: AppColors.warning,
                        ).animate().fadeIn(duration: 400.ms, delay: 240.ms).slideY(
                            begin: 0.25, end: 0, duration: 400.ms, delay: 240.ms),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _OverallProgress(rate: tp.completionRate)
                      .animate()
                      .fadeIn(duration: 400.ms, delay: 300.ms)
                      .slideY(begin: 0.25, end: 0, duration: 400.ms, delay: 300.ms),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Status filters ─────────────────────────────────────────
            FilterBar(
              selected: _filter,
              onSelect: (s) => setState(() => _filter = s),
            ),
            const SizedBox(height: 4),

            // ── Intern filter ──────────────────────────────────────────
            if (internNames.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: _InternFilter(
                  internNames: internNames,
                  selected: _internFilter,
                  onChanged: (v) => setState(() => _internFilter = v),
                ),
              ),

            // ── Task list ──────────────────────────────────────────────
            Expanded(
              child: tp.loading
                  ? const TaskShimmerList(itemCount: 6)
                  : tp.error != null
                      ? ErrorView(message: tp.error!)
                      : RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: _refresh,
                          child: filtered.isEmpty
                              ? ListView(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  children: const [
                                    SizedBox(height: 70),
                                    EmptyView(
                                      title: 'No tasks match',
                                      subtitle:
                                          'Try a different filter, or assign a new task.',
                                    ),
                                  ],
                                )
                              : ListView.separated(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  padding:
                                      const EdgeInsets.fromLTRB(20, 8, 20, 100),
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, i) {
                                    final task = filtered[i];
                                    final delay = (i * 70).ms;
                                    return TaskCard(
                                      task: task,
                                      showAssignee: true,
                                      onTap: () => Navigator.of(context).push<bool>(
                                        AppRoutes.slideFromRight<bool>(
                                          TaskDetailScreen(taskId: task.id),
                                        ),
                                      ),
                                    )
                                        .animate()
                                        .fadeIn(duration: 340.ms, delay: delay)
                                        .slideY(
                                            begin: 0.15,
                                            end: 0,
                                            duration: 340.ms,
                                            delay: delay);
                                  },
                                ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Thin card with an animated gradient progress bar for overall completion.
class _OverallProgress extends StatelessWidget {
  final double rate;

  const _OverallProgress({required this.rate});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE4EEF8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Overall completion',
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark),
              ),
              const Spacer(),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: rate.clamp(0.0, 1.0)),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => Text(
                  '${(v * 100).round()}%',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: rate.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => ClipRRect(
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
                          colors: [AppColors.primary, AppColors.primaryDark],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dropdown to filter the whole task list by intern.
class _InternFilter extends StatelessWidget {
  final Map<String, String> internNames;
  final String? selected;
  final ValueChanged<String?> onChanged;

  const _InternFilter({
    required this.internNames,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.filter_alt_outlined,
                size: 18, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String?>(
                  value: selected,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('All interns',
                          style: TextStyle(fontSize: 13.5)),
                    ),
                    for (final entry in internNames.entries)
                      DropdownMenuItem<String?>(
                        value: entry.key,
                        child: Text(
                          entry.value,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13.5),
                        ),
                      ),
                  ],
                  onChanged: onChanged,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
