
import '../entities/task.dart';
import '../repositories/task_repository.dart';

class GetProjectTasksUsecase {
  const GetProjectTasksUsecase(this.repository);

  final TaskRepository repository;

  Stream<List<Task>> call(String projectId) {
    return repository.getProjectTasks(projectId);
  }
}
