
import '../entities/task.dart';
import '../repositories/task_repository.dart';

class GetProjectTasksUsecase {
  const GetProjectTasksUsecase(this.repository);

  final TaskRepository repository;

 Stream<List<Task>> call({
  required String projectId,
  required String workspaceId,
}) {
  return repository.getProjectTasks(
    projectId: projectId,
    workspaceId: workspaceId,
  );
}
}
