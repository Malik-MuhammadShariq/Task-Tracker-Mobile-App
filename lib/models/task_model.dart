import 'package:cloud_firestore/cloud_firestore.dart';

/// The three possible states of a task.
enum TaskStatus { pending, inProgress, completed }

extension TaskStatusX on TaskStatus {
  /// Wire format used inside Firestore documents.
  String get id => switch (this) {
        TaskStatus.pending => 'pending',
        TaskStatus.inProgress => 'inProgress',
        TaskStatus.completed => 'completed',
      };

  /// Human readable label shown in the UI.
  String get label => switch (this) {
        TaskStatus.pending => 'Pending',
        TaskStatus.inProgress => 'In Progress',
        TaskStatus.completed => 'Completed',
      };
}

/// Parses a stored status string back into a [TaskStatus].
TaskStatus taskStatusFromId(String? id) => TaskStatus.values
    .firstWhere((s) => s.id == id, orElse: () => TaskStatus.pending);

/// A single task in the tracker.
class TaskModel {
  final String id;
  final String title;
  final String description;

  /// User id of the intern this task belongs to.
  final String assignedTo;
  final String assignedToName;

  /// Display name of whoever created/assigned the task.
  final String assignedBy;

  final TaskStatus status;
  final DateTime createdAt;
  final DateTime? dueDate;

  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.assignedTo,
    required this.assignedToName,
    required this.assignedBy,
    required this.status,
    required this.createdAt,
    this.dueDate,
  });

  /// 0.0 → pending, 0.5 → in progress, 1.0 → completed.
  /// Used by the animated progress indicators.
  double get progress => switch (status) {
        TaskStatus.pending => 0.0,
        TaskStatus.inProgress => 0.5,
        TaskStatus.completed => 1.0,
      };

  TaskModel copyWith({
    String? title,
    String? description,
    String? assignedTo,
    String? assignedToName,
    String? assignedBy,
    TaskStatus? status,
    DateTime? createdAt,
    DateTime? dueDate,
  }) =>
      TaskModel(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        assignedTo: assignedTo ?? this.assignedTo,
        assignedToName: assignedToName ?? this.assignedToName,
        assignedBy: assignedBy ?? this.assignedBy,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
        dueDate: dueDate ?? this.dueDate,
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'assignedTo': assignedTo,
        'assignedToName': assignedToName,
        'assignedBy': assignedBy,
        'status': status.id,
        'createdAt': Timestamp.fromDate(createdAt),
        'dueDate': dueDate == null ? null : Timestamp.fromDate(dueDate!),
      };

  factory TaskModel.fromMap(Map<String, dynamic> map, String id) =>
      TaskModel(
        id: id,
        title: map['title'] as String? ?? '',
        description: map['description'] as String? ?? '',
        assignedTo: map['assignedTo'] as String? ?? '',
        assignedToName: map['assignedToName'] as String? ?? '',
        assignedBy: map['assignedBy'] as String? ?? '',
        status: taskStatusFromId(map['status'] as String?),
        createdAt: map['createdAt'] is Timestamp
            ? (map['createdAt'] as Timestamp).toDate()
            : DateTime.now(),
        dueDate:
            map['dueDate'] is Timestamp ? (map['dueDate'] as Timestamp).toDate() : null,
      );
}
