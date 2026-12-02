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
import '../widgets/animated_progress_ring.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/filter_bar.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/task_card.dart';
import 'add_edit_task_screen.dart';
import 'task_detail_screen.dart';

/// Intern home: personal progress header, status filters and the live
/// list of tasks assigned to the signed-in intern.
class InternDashboard extends StatefulWidget {
  const InternDashboard({super.key});

  @override
  State<InternDashboard> createState() => _InternDashboardState();
}

class _InternDashboardState extends State<InternDashboard> {
  TaskStatus? _filter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _subscribe());
  }

  void _subscribe() {
    if (!mounted) return;
    final user = context.read<AuthProvider>().user;
    if (user != null) context.read<TaskProvider>().subscribeToUserTasks(user.id);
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
    final filtered =
        _filter == null ? all : all.where((t) => t.status == _filter).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${user.name.split(' ').first} 👋',
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textDark),
            ),
            const Text(
              "Let's crush your tasks today",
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
        label: 'Add Task',
        onPressed: () => Navigator.of(context).push<bool>(
          AppRoutes.slideFromRight<bool>(const AddEditTaskScreen(isAdmin: false)),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ── Progress header ────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: _ProgressHeader(
                total: all.length,
                completed: tp.completed,
                inProgress: tp.inProgress,
                pending: tp.pending,
              )
                  .animate()
                  .fadeIn(duration: 500.ms)
                  .slideY(
                      begin: 0.25, end: 0, duration: 500.ms, curve: Curves.easeOutCubic),
            ),
            const SizedBox(height: 12),

            // ── Status filters ─────────────────────────────────────────
            FilterBar(
              selected: _filter,
              onSelect: (s) => setState(() => _filter = s),
            ),
            const SizedBox(height: 6),

            // ── Task list / shimmer / empty / error ────────────────────
            Expanded(
              child: tp.loading
                  ? const TaskShimmerList()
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
                                    EmptyView(),
                                  ],
                                )
                              : ListView.separated(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, i) {
                                    final task = filtered[i];
                                    final delay = (i * 70).ms;
                                    return TaskCard(
                                      task: task,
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

/// Gradient header with the animated progress ring and mini stats.
class _ProgressHeader extends StatelessWidget {
  final int total;
  final int completed;
  final int inProgress;
  final int pending;

  const _ProgressHeader({
    required this.total,
    required this.completed,
    required this.inProgress,
    required this.pending,
  });

  @override
  Widget build(BuildContext context) {
    final rate = total == 0 ? 0.0 : completed / total;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.32),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          AnimatedProgressRing(
            progress: rate,
            size: 92,
            color: Colors.white,
            trackColor: Colors.white24,
            centerLabel: '${(rate * 100).round()}%',
            centerSubLabel: 'done',
            centerStyle: const TextStyle(
                color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800),
            subStyle: const TextStyle(
                color: Colors.white70,
                fontSize: 10.5,
                fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Progress',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  '$completed of $total tasks completed',
                  style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: _MiniStat(value: pending, label: 'Pending')),
                    const SizedBox(width: 10),
                    Expanded(child: _MiniStat(value: inProgress, label: 'Active')),
                    const SizedBox(width: 10),
                    Expanded(child: _MiniStat(value: completed, label: 'Done')),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final int value;
  final String label;

  const _MiniStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            '$value',
            style: const TextStyle(
                color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
                color: Colors.white70,
                fontSize: 10.5,
                fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
