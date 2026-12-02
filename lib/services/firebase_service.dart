import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/task_model.dart';
import '../models/user_model.dart';

/// Firestore structure used by this app:
///
///   users/{userId}   → { name, email, role }         role = 'intern' | 'admin'
///   tasks/{taskId}   → { title, description, assignedTo, assignedToName,
///                        assignedBy, status, createdAt, dueDate }
///
/// Notes:
///  * Task lists are sorted on the client (newest first) on purpose, so no
///    composite Firestore index is required for the demo.
///  * Timestamps are stored as Firestore Timestamps.
class FirebaseService {
  FirebaseService._();

  static final FirebaseService instance = FirebaseService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _tasks =>
      _db.collection('tasks');
  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  // ── Users ──────────────────────────────────────────────────────────────

  /// Creates or updates a user document. The document id is the user id
  /// (for this demo the user id is the normalized email address).
  Future<void> saveUser(AppUser user) =>
      _users.doc(user.id).set(user.toMap());

  /// Live stream of all intern accounts (used for task assignment).
  Stream<List<AppUser>> getInterns() => _users
      .where('role', isEqualTo: 'intern')
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => AppUser.fromMap(d.data(), d.id))
          .toList());

  // ── Tasks ──────────────────────────────────────────────────────────────

  /// Adds a task and returns the new document id.
  Future<String> addTask(TaskModel task) async {
    final ref = await _tasks.add(task.toMap());
    return ref.id;
  }

  /// Replaces the mutable fields of an existing task.
  Future<void> updateTask(TaskModel task) =>
      _tasks.doc(task.id).update(task.toMap());

  /// Updates only the status (plus a server timestamp) — used by the
  /// optimistic status chips.
  Future<void> updateTaskStatus(String taskId, TaskStatus status) =>
      _tasks.doc(taskId).update({
        'status': status.id,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  Future<void> deleteTask(String taskId) => _tasks.doc(taskId).delete();

  /// Live stream of the tasks assigned to one intern.
  Stream<List<TaskModel>> getTasksForUser(String userId) => _tasks
      .where('assignedTo', isEqualTo: userId)
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => TaskModel.fromMap(d.data(), d.id))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  /// Live stream of every task (admin view).
  Stream<List<TaskModel>> getAllTasks() => _tasks.snapshots().map((snap) =>
      snap.docs
          .map((d) => TaskModel.fromMap(d.data(), d.id))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  // ── Demo data ──────────────────────────────────────────────────────────

  /// Seeds three demo interns and a handful of tasks so the app is
  /// explorable immediately. Triggered from the login screen.
  ///
  /// Any Firestore failure (e.g. PERMISSION_DENIED when the Cloud Firestore
  /// API is disabled for the project) is caught here and rethrown as a
  /// readable [Exception], so the UI can show a helpful message instead of
  /// an endless spinner.
  Future<void> seedDemoData() async {
    try {
      await _seedDemoDataInternal();
    } catch (e) {
      final details = e is FirebaseException
          ? (e.message ?? e.code)
          : e.toString();
      throw Exception(
        'Could not load demo data. Make sure Firestore is enabled in your '
        'Firebase Console (Build → Firestore Database → Create database → '
        'Test mode), then try again. Details: $details',
      );
    } finally {
      // The service keeps no loading flags of its own — the login screen
      // owns the spinner and always resets it in its own finally block.
    }
  }

  Future<void> _seedDemoDataInternal() async {
    final now = DateTime.now();

    final interns = [
      AppUser(
          id: 'ahmed@internee.pk',
          name: 'Ahmed Khan',
          email: 'ahmed@internee.pk',
          role: 'intern'),
      AppUser(
          id: 'sara@internee.pk',
          name: 'Sara Ali',
          email: 'sara@internee.pk',
          role: 'intern'),
      AppUser(
          id: 'usman@internee.pk',
          name: 'Usman Tariq',
          email: 'usman@internee.pk',
          role: 'intern'),
    ];
    for (final intern in interns) {
      await saveUser(intern);
    }

    final demoTasks = <TaskModel>[
      TaskModel(
        id: '',
        title: 'Setup Flutter development environment',
        description:
            'Install Flutter SDK, Android Studio and configure the emulator for the team project.',
        assignedTo: interns[0].id,
        assignedToName: interns[0].name,
        assignedBy: 'Admin',
        status: TaskStatus.completed,
        createdAt: now.subtract(const Duration(days: 4)),
        dueDate: now.subtract(const Duration(days: 2)),
      ),
      TaskModel(
        id: '',
        title: 'Build onboarding UI screens',
        description:
            'Implement login, signup and role selection screens using the shared design system.',
        assignedTo: interns[0].id,
        assignedToName: interns[0].name,
        assignedBy: 'Admin',
        status: TaskStatus.inProgress,
        createdAt: now.subtract(const Duration(days: 2)),
        dueDate: now.add(const Duration(days: 1)),
      ),
      TaskModel(
        id: '',
        title: 'Integrate Firestore CRUD for tasks',
        description:
            'Add create, read, update and delete operations for the tasks collection.',
        assignedTo: interns[1].id,
        assignedToName: interns[1].name,
        assignedBy: 'Admin',
        status: TaskStatus.inProgress,
        createdAt: now.subtract(const Duration(days: 1)),
        dueDate: now.add(const Duration(days: 3)),
      ),
      TaskModel(
        id: '',
        title: 'Write unit tests for view models',
        description:
            'Cover the task and auth view models with widget and unit tests.',
        assignedTo: interns[1].id,
        assignedToName: interns[1].name,
        assignedBy: 'Admin',
        status: TaskStatus.pending,
        createdAt: now,
        dueDate: now.add(const Duration(days: 5)),
      ),
      TaskModel(
        id: '',
        title: 'Design app illustrations',
        description:
            'Create empty-state and success illustrations for the mobile app.',
        assignedTo: interns[2].id,
        assignedToName: interns[2].name,
        assignedBy: 'Admin',
        status: TaskStatus.pending,
        createdAt: now,
        dueDate: now.add(const Duration(days: 7)),
      ),
    ];
    for (final task in demoTasks) {
      await addTask(task);
    }
  }
}
