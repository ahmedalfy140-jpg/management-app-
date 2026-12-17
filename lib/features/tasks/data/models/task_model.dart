
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/task.dart';

class TaskModel extends Task {
  const TaskModel({
    required super.id,
    required super.projectId,
    required super.workspaceId,
    required super.title,
    required super.description,
    required super.status,
    required super.priority,
    required super.createdBy,
    required super.createdAt,
    super.assigneeId,
    super.dueDate,
  });

  factory TaskModel.fromFirestore(
    Map<String, dynamic> json,
    String id,
  ) {
    return TaskModel(
      id: id,
      projectId: json['projectId'] as String? ?? '',
      workspaceId: json['workspaceId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: TaskStatus.values.firstWhere(
        (value) => value.name == json['status'],
        orElse: () => TaskStatus.todo,
      ),
      priority: TaskPriority.values.firstWhere(
        (value) => value.name == json['priority'],
        orElse: () => TaskPriority.medium,
      ),
      createdBy: json['createdBy'] as String? ?? '',
      assigneeId: json['assigneeId'] as String?,
      dueDate: (json['dueDate'] as Timestamp?)?.toDate(),
      createdAt:
          (json['createdAt'] as Timestamp?)?.toDate() ??
          DateTime.now(),
    );
  }
}
