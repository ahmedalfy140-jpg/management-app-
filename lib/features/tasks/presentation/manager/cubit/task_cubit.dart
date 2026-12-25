
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:project_management_app/features/dashboard/domain/entities/dashboard_activity.dart';
import 'package:project_management_app/features/dashboard/domain/usecases/create_dashboard_activity_usecase.dart';
import 'package:project_management_app/features/tasks/domain/usecases/delete_task_usecase.dart';
import 'package:project_management_app/features/tasks/domain/usecases/update_task_status_usecase.dart';

import '../../../domain/entities/task.dart';
import '../../../domain/usecases/create_task_usecase.dart';
import '../../../domain/usecases/get_project_tasks_usecase.dart';
import 'task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  TaskCubit({
    required CreateTaskUsecase createTask,
    required GetProjectTasksUsecase getProjectTasks,
    required UpdateTaskStatusUsecase updateTaskStatus,
    required DeleteTaskUseCase deleteTask,
    required CreateDashboardActivityUsecase createDashboardActivity,
  })  : _createTask = createTask,
        _getProjectTasks = getProjectTasks,
        _updateTaskStatus = updateTaskStatus,
        _deleteTask = deleteTask,
        _createDashboardActivity = createDashboardActivity,
        super(const TaskInitial());

  final CreateTaskUsecase _createTask;
  final GetProjectTasksUsecase _getProjectTasks;
  final UpdateTaskStatusUsecase _updateTaskStatus;
  final DeleteTaskUseCase _deleteTask;
  final CreateDashboardActivityUsecase _createDashboardActivity;

  StreamSubscription<List<Task>>? _tasksSubscription;

  Future<void> createTask({
    required String projectId,
    required String workspaceId,
    required String title,
    required String description,
    required TaskPriority priority,
    required String createdBy,
    required String userName,
    String? assigneeId,
    DateTime? dueDate,
  }) async {
    emit(const TaskOperationLoading());

    try {
      final task = await _createTask(
        projectId: projectId,
        workspaceId: workspaceId,
        title: title,
        description: description,
        priority: priority,
        createdBy: createdBy,
        assigneeId: assigneeId,
        dueDate: dueDate,
      );

      // Log task creation activity
      try {
        await _createDashboardActivity(
          workspaceId: workspaceId,
          userId: createdBy,
          userName: userName,
          type: ActivityType.taskCreated,
          targetId: task.id,
          targetName: task.title,
        );
      } catch (error) {
        debugPrint('Failed to log task activity: $error');
      }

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
  required String workspaceId,
  required String userId,
  required String userName,
  required String taskName,
}) async {
  try {
    await _updateTaskStatus(
      taskId: taskId,
      status: status,
    );

    // Log task status change activity
    try {
      await _createDashboardActivity(
        workspaceId: workspaceId,
        userId: userId,
        userName: userName,
        type: ActivityType.taskStatusChanged,
        targetId: taskId,
        targetName: taskName,
      );
    } catch (error) {
      debugPrint('Failed to log task status activity: $error');
    }
  } catch (error) {
    emit(TaskFailure(error.toString()));
  }
}

  Future<void> deleteTask({required String taskId}) async {
    try {
      emit(TaskOperationLoading());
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
