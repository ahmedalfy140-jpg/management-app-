import 'package:project_management_app/features/tasks/domain/entities/task.dart';
import 'package:project_management_app/features/tasks/domain/repositories/task_repository.dart';

class UpdateTaskStatusUsecase {
  final TaskRepository repository;

  UpdateTaskStatusUsecase(this.repository);
  Future<void> call ({ required String taskId, required TaskStatus status }) {
    return repository.updateTaskStatus(taskId: taskId, status: status);
  }
}