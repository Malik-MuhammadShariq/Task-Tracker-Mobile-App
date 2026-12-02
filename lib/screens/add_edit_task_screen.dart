import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../services/firebase_service.dart';
import '../utils/constants.dart';

/// Create / edit a task.
///  • Intern (isAdmin: false) → personal task assigned to themselves.
///  • Admin   (isAdmin: true)  → task assigned to a chosen intern.
///  • Pass [task] to edit an existing one (status becomes selectable).
class AddEditTaskScreen extends StatefulWidget {
  final bool isAdmin;
  final TaskModel? task;

  const AddEditTaskScreen({super.key, required this.isAdmin, this.task});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;

  late TaskStatus _status;
  DateTime? _dueDate;
  String? _selectedInternId;
  List<AppUser> _interns = [];
  bool _saving = false;

  bool get _isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.task?.title ?? '');
    _descCtrl = TextEditingController(text: widget.task?.description ?? '');
    _status = widget.task?.status ?? TaskStatus.pending;
    _dueDate = widget.task?.dueDate;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 2)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme:
              Theme.of(context).colorScheme.copyWith(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    if (widget.isAdmin && !_isEdit && _selectedInternId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please choose an intern to assign the task to.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    final selectedIntern =
        _interns.where((u) => u.id == _selectedInternId).firstOrNull;

    final task = TaskModel(
      id: widget.task?.id ?? '',
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      assignedTo: widget.task?.assignedTo ??
          (widget.isAdmin ? (selectedIntern?.id ?? '') : user.id),
      assignedToName: widget.task?.assignedToName ??
          (widget.isAdmin ? (selectedIntern?.name ?? '') : user.name),
      assignedBy: widget.task?.assignedBy ?? user.name,
      status: _status,
      createdAt: widget.task?.createdAt ?? DateTime.now(),
      dueDate: _dueDate,
    );

    setState(() => _saving = true);
    try {
      final tp = context.read<TaskProvider>();
      if (_isEdit) {
        await tp.updateTask(task);
      } else {
        await tp.addTask(task);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Could not save task: $e'),
              backgroundColor: AppColors.danger),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEdit
            ? 'Edit Task'
            : (widget.isAdmin ? 'Assign Task' : 'New Task')),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              // ── Intern picker (admin, new tasks only) ────────────────
              if (widget.isAdmin && !_isEdit)
                _internSelector()
                    .animate()
                    .fadeIn(duration: 400.ms, delay: 60.ms)
                    .slideY(
                        begin: 0.25, end: 0, duration: 400.ms, delay: 60.ms),

              // ── Title ────────────────────────────────────────────────
              TextFormField(
                controller: _titleCtrl,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  hintText: 'Task title',
                  prefixIcon:
                      Icon(Icons.title_rounded, size: 20, color: AppColors.primary),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Please enter a title' : null,
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 120.ms)
                  .slideY(begin: 0.25, end: 0, duration: 400.ms, delay: 120.ms),
              const SizedBox(height: 14),

              // ── Description ──────────────────────────────────────────
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Description (optional)',
                ),
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 180.ms)
                  .slideY(begin: 0.25, end: 0, duration: 400.ms, delay: 180.ms),
              const SizedBox(height: 14),

              // ── Due date ─────────────────────────────────────────────
              _dueDateTile()
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 240.ms)
                  .slideY(begin: 0.25, end: 0, duration: 400.ms, delay: 240.ms),

              // ── Status (edit mode only) ──────────────────────────────
              if (_isEdit) ...[
                const SizedBox(height: 20),
                const Text(
                  'Status',
                  style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final (i, s) in TaskStatus.values.indexed)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
                          child: GestureDetector(
                            onTap: () => setState(() => _status = s),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color:
                                    _status == s ? statusColor(s) : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _status == s
                                      ? statusColor(s)
                                      : AppColors.border,
                                ),
                              ),
                              child: Text(
                                s.label,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _status == s
                                      ? Colors.white
                                      : AppColors.textMuted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ).animate().fadeIn(duration: 400.ms, delay: 300.ms).slideY(
                    begin: 0.25, end: 0, duration: 400.ms, delay: 300.ms),
              ],

              const SizedBox(height: 28),

              // ── Submit ───────────────────────────────────────────────
              _SubmitButton(
                label: _isEdit
                    ? 'Save Changes'
                    : (widget.isAdmin ? 'Assign Task' : 'Add Task'),
                busy: _saving,
                onPressed: _submit,
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 360.ms)
                  .slideY(begin: 0.3, end: 0, duration: 400.ms, delay: 360.ms),
            ],
          ),
        ),
      ),
    );
  }

  // ── Sub-widgets ──────────────────────────────────────────────────────

  Widget _internSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Assign to',
          style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark),
        ),
        const SizedBox(height: 8),
        StreamBuilder<List<AppUser>>(
          stream: FirebaseService.instance.getInterns(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting && !snap.hasData) {
              return Container(
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            }
            final interns = snap.data ?? [];
            _interns = interns;

            if (interns.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        size: 18, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'No interns yet — ask interns to sign in once and they will appear here.',
                        style: const TextStyle(
                            fontSize: 12.5, color: AppColors.textDark),
                      ),
                    ),
                  ],
                ),
              );
            }

            final value =
                interns.any((u) => u.id == _selectedInternId)
                    ? _selectedInternId
                    : interns.first.id;
            _selectedInternId ??= value;

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: value,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  items: [
                    for (final u in interns)
                      DropdownMenuItem(
                        value: u.id,
                        child: Text(
                          u.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _selectedInternId = v),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _dueDateTile() {
    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.event_rounded, size: 20, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _dueDate == null
                    ? 'Set due date (optional)'
                    : DateFormat('EEE, MMM d, yyyy').format(_dueDate!),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _dueDate == null
                      ? AppColors.textMuted
                      : AppColors.textDark,
                ),
              ),
            ),
            if (_dueDate != null)
              GestureDetector(
                onTap: () => setState(() => _dueDate = null),
                child: const Icon(Icons.close_rounded,
                    size: 18, color: AppColors.textMuted),
              )
            else
              const Icon(Icons.chevron_right_rounded,
                  size: 20, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

/// Gradient submit button with press scale and busy spinner.
class _SubmitButton extends StatefulWidget {
  final String label;
  final bool busy;
  final VoidCallback onPressed;

  const _SubmitButton({
    required this.label,
    required this.busy,
    required this.onPressed,
  });

  @override
  State<_SubmitButton> createState() => _SubmitButtonState();
}

class _SubmitButtonState extends State<_SubmitButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.busy ? null : widget.onPressed,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: _pressed ? 6 : 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: widget.busy
                  ? const SizedBox(
                      key: ValueKey('loading'),
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      widget.label,
                      key: const ValueKey('label'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
