
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:project_management_app/features/dashboard/domain/entities/dashboard_activity.dart';
import 'package:project_management_app/features/dashboard/domain/usecases/create_dashboard_activity_usecase.dart';
import 'package:project_management_app/features/projects/domain/entities/projects_intities.dart';
import 'package:project_management_app/features/projects/domain/usecase/create_project_usecase.dart';
import 'package:project_management_app/features/projects/domain/usecase/delete_project_usecase.dart';
import 'package:project_management_app/features/projects/domain/usecase/get_workspace_projects_usecase.dart';

import 'project_state.dart';

class ProjectCubit extends Cubit<ProjectState> {
  ProjectCubit({
    required CreateProjectUsecase createProject,
    required GetWorkspaceProjectsUsecase getWorkspaceProjects,
    required DeleteProjectUsecase deleteProject,
    required CreateDashboardActivityUsecase createDashboardActivity,
  })  : _createProject = createProject,
        _getWorkspaceProjects = getWorkspaceProjects,
        _deleteProjectUsecase = deleteProject,
        _createDashboardActivity = createDashboardActivity,
        super(const ProjectInitial());

  final CreateProjectUsecase _createProject;
  final GetWorkspaceProjectsUsecase _getWorkspaceProjects;
  final DeleteProjectUsecase _deleteProjectUsecase;
  final CreateDashboardActivityUsecase _createDashboardActivity;

  StreamSubscription<List<Project>>? _projectsSubscription;

  Future<void> createProject({
    required String workspaceId,
    required String name,
    required String description,
    required String ownerId,
    required String userName,
  }) async {
    emit(const ProjectOperationLoading());

    try {
      final project = await _createProject(
        workspaceId: workspaceId,
        name: name,
        description: description,
        ownerId: ownerId,
      );

      // Log project creation activity
      try {
        await _createDashboardActivity(
          workspaceId: workspaceId,
          userId: ownerId,
          userName: userName,
          type: ActivityType.projectCreated,
          targetId: project.id,
          targetName: project.name,
        );
      } catch (error) {
        debugPrint('Failed to log project activity: $error');
      }

      emit(ProjectCreated(project));

      watchProjects(workspaceId);
    } catch (error) {
      emit(ProjectFailure(error.toString()));
    }
  }

  void watchProjects(String workspaceId) {
    _projectsSubscription?.cancel();

    emit(const ProjectsLoading());

    _projectsSubscription = _getWorkspaceProjects(workspaceId).listen(
      (projects) {
        emit(ProjectsLoaded(projects));
      },
      onError: (error) {
        emit(ProjectFailure(error.toString()));
      },
    );
  }

  Future<void> deleteProject({required String projectId}) async {
    try {
      emit(ProjectOperationLoading());

      await _deleteProjectUsecase(projectId: projectId);
    } catch (error) {
      emit(ProjectFailure(error.toString()));
    }
  }

  @override
  Future<void> close() async {
    await _projectsSubscription?.cancel();
    return super.close();
  }
}
