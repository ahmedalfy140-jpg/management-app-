import 'package:equatable/equatable.dart';

enum TaskStatus { todo, inprogress, done }

enum TaskPriority { low, medium, high }

class Task extends Equatable {
  final String id;
  final String projectId;
  final String workspaceId;
  final String title;
  final String description;
  final TaskStatus status;
  final TaskPriority priority;
  final String createdBy;
  final String? assigneeId;
  final DateTime? dueDate;
  final DateTime createdAt;

  const Task({
    required this.id,
    required this.projectId,
    required this.workspaceId,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.createdBy,
    required this.assigneeId,
    required this.dueDate,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    projectId,
    workspaceId,
    title,
    description,
    status,
    priority,
    createdBy,
    assigneeId,
    dueDate,
    createdAt,
  ];
}
