import 'package:project_management_app/features/tasks/data/data/task_remote_data_source.dart';

import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';

class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl({required TaskRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  final TaskRemoteDataSource _remoteDataSource;

  @override
  Future<Task> createTask({
    required String projectId,
    required String workspaceId,
    required String title,
    required String description,
    required TaskPriority priority,
    required String createdBy,
    String? assigneeId,
    DateTime? dueDate,
  }) {
    return _remoteDataSource.createTask(
      projectId: projectId,
      workspaceId: workspaceId,
      title: title,
      description: description,
      priority: priority,
      createdBy: createdBy,
      assigneeId: assigneeId,
      dueDate: dueDate,
    );
  }

  @override
  Stream<List<Task>> getProjectTasks({
    required String projectId,
    required String workspaceId,
  }) {
    return _remoteDataSource.getProjectTasks(
      projectId: projectId,
      workspaceId: workspaceId,
    );
  }

  @override
  Future<void> updateTaskStatus({
    required String taskId,
    required TaskStatus status,
  }) {
    return _remoteDataSource.updateTaskStatus(
      taskId: taskId,
      status: status,
    );
  }

  @override
  Future<void> deleteTask({required String taskId}) {
    return _remoteDataSource.deleteTask(taskId: taskId);
  }
}