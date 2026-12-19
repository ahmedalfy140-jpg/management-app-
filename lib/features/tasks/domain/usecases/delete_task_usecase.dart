import '../repositories/task_repository.dart';

class DeleteTaskUseCase {
  final TaskRepository repository;

  DeleteTaskUseCase(this.repository);

  Future<void> call({required String taskId}) {
    return repository.deleteTask(taskId: taskId);
  }
}