import 'package:project_management_app/features/tasks/domain/entities/task.dart';
import 'package:project_management_app/features/tasks/domain/repositories/task_repository.dart';

class CreateTaskUsecase {
  final TaskRepository repository;

  CreateTaskUsecase(this.repository);
  Future<Task> call({
    required String projectId,
    required String workspaceId,
    required String title,
    required String description,
    required TaskPriority priority,
    required String createdBy,
    String? assigneeId,
    DateTime? dueDate,
  }) {
    return repository.createTask(
      projectId: projectId,
      workspaceId: workspaceId,
      title: title,
      description: description,
      priority: priority,
      createdBy: createdBy,
    );
  }
}
