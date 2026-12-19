
import 'package:project_management_app/features/tasks/domain/entities/task.dart';

abstract class TaskRepository {
  Future<Task> createTask({
    required String projectId,
    required String workspaceId,
    required String title,
    required String description,
    required TaskPriority priority,
    required String createdBy,
    String? assigneeId,
    DateTime? dueDate,
  });

  Stream<List<Task>> getProjectTasks({
    required String projectId,
    required String workspaceId,
  });

  Future<void> updateTaskStatus({
    required String taskId,
    required TaskStatus status,
  });

  Future<void> deleteTask({
    required String taskId,
  });
}
