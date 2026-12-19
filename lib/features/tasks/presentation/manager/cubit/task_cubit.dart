import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project_management_app/features/tasks/domain/usecases/update_task_status_usecase.dart';

import '../../../domain/entities/task.dart';
import '../../../domain/usecases/create_task_usecase.dart';
import '../../../domain/usecases/delete_task_usecase.dart';
import '../../../domain/usecases/get_project_tasks_usecase.dart';
import 'task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  TaskCubit({
    required CreateTaskUsecase createTask,
    required GetProjectTasksUsecase getProjectTasks,
    required UpdateTaskStatusUsecase updateTaskStatus,
    required DeleteTaskUseCase deleteTask,
  })  : _createTask = createTask,
        _getProjectTasks = getProjectTasks,
        _updateTaskStatus = updateTaskStatus,
        _deleteTask = deleteTask,
        super(const TaskInitial());

  final CreateTaskUsecase _createTask;
  final GetProjectTasksUsecase _getProjectTasks;
  final UpdateTaskStatusUsecase _updateTaskStatus;
  final DeleteTaskUseCase _deleteTask;

  StreamSubscription<List<Task>>? _tasksSubscription;

  Future<void> createTask({
    required String projectId,
    required String workspaceId,
    required String title,
    required String description,
    required TaskPriority priority,
    required String createdBy,
    String? assigneeId,
    DateTime? dueDate,
  }) async {
    emit(const TaskOperationLoading());

    try {
      await _createTask(
        projectId: projectId,
        workspaceId: workspaceId,
        title: title,
        description: description,
        priority: priority,
        createdBy: createdBy,
        assigneeId: assigneeId,
        dueDate: dueDate,
      );

      watchTasks(
        projectId: projectId,
        workspaceId: workspaceId,
      );
    } catch (error) {
      emit(TaskFailure(error.toString()));
    }
  }

  void watchTasks({
    required String projectId,
    required String workspaceId,
  }) {
    _tasksSubscription?.cancel();

    emit(const TasksLoading());

    _tasksSubscription = _getProjectTasks(
      projectId: projectId,
      workspaceId: workspaceId,
    ).listen(
      (tasks) => emit(TasksLoaded(tasks)),
      onError: (error) => emit(TaskFailure(error.toString())),
    );
  }

  Future<void> updateTaskStatus({
    required String taskId,
    required TaskStatus status,
  }) async {
    try {
      await _updateTaskStatus(
        taskId: taskId,
        status: status,
      );
    } catch (error) {
      emit(TaskFailure(error.toString()));
    }
  }

  Future<void> deleteTask({
    required String taskId,
  }) async {
    try {
      emit(const TaskOperationLoading());

      await _deleteTask(taskId: taskId);
    } catch (error) {
      emit(TaskFailure(error.toString()));
    }
  }

  @override
  Future<void> close() async {
    await _tasksSubscription?.cancel();
    return super.close();
  }
}