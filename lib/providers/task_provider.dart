import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/task_model.dart';
import '../services/firebase_service.dart';

/// Owns the live task list and all mutations.
/// One subscription is active at a time — switching between the intern
/// and admin dashboards simply swaps the stream.
class TaskProvider extends ChangeNotifier {
  TaskProvider({FirebaseService? service})
      : _service = service ?? FirebaseService.instance;

  final FirebaseService _service;

  StreamSubscription<List<TaskModel>>? _subscription;
  List<TaskModel> _tasks = [];
  bool _loading = true;
  String? _error;

  List<TaskModel> get tasks => List.unmodifiable(_tasks);
  bool get loading => _loading;
  String? get error => _error;

  // ── Derived stats (used by both dashboards) ────────────────────────────

  int get total => _tasks.length;
  int get completed =>
      _tasks.where((t) => t.status == TaskStatus.completed).length;
  int get inProgress =>
      _tasks.where((t) => t.status == TaskStatus.inProgress).length;
  int get pending => _tasks.where((t) => t.status == TaskStatus.pending).length;
  double get completionRate => total == 0 ? 0 : completed / total;

  // ── Subscriptions ──────────────────────────────────────────────────────

  void subscribeToUserTasks(String userId) =>
      _start(_service.getTasksForUser(userId));

  void subscribeToAllTasks() => _start(_service.getAllTasks());

  void _start(Stream<List<TaskModel>> stream) {
    _subscription?.cancel();
    _loading = true;
    _error = null;
    notifyListeners();
    _subscription = stream.listen(
      (tasks) {
        _tasks = tasks;
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _error = e.toString();
        _loading = false;
        notifyListeners();
      },
    );
  }

  /// Cancels the active subscription (called when a dashboard is left).
  void unsubscribe() {
    _subscription?.cancel();
    _subscription = null;
    _tasks = [];
    _loading = true;
    _error = null;
  }

  // ── Mutations ──────────────────────────────────────────────────────────

  Future<void> addTask(TaskModel task) => _service.addTask(task);

  Future<void> updateTask(TaskModel task) async {
    final i = _tasks.indexWhere((t) => t.id == task.id);
    if (i != -1) {
      _tasks[i] = task;
      notifyListeners();
    }
    await _service.updateTask(task);
  }

  /// Optimistic status update — the UI reacts instantly, then Firestore
  /// confirms in the background.
  Future<void> updateStatus(String taskId, TaskStatus status) async {
    final i = _tasks.indexWhere((t) => t.id == taskId);
    if (i != -1) {
      _tasks[i] = _tasks[i].copyWith(status: status);
      notifyListeners();
    }
    await _service.updateTaskStatus(taskId, status);
  }

  Future<void> deleteTask(String taskId) async {
    _tasks.removeWhere((t) => t.id == taskId);
    notifyListeners();
    await _service.deleteTask(taskId);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
