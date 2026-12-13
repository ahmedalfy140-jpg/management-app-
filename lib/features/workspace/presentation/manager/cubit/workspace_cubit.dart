import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project_management_app/features/workspace/domain/entities/workspace_entity.dart';
import 'package:project_management_app/features/workspace/domain/usecases/create_workspace_usecase.dart';
import 'package:project_management_app/features/workspace/domain/usecases/get_user_workspaces_usecase.dart';


import 'workspace_state.dart';

class WorkspaceCubit extends Cubit<WorkspaceState> {
  WorkspaceCubit({
    required CreateWorkspaceUsecase createWorkspace,
    required GetUserWorkspacesUsecase getUserWorkspaces,
  })  : _createWorkspace = createWorkspace,
        _getUserWorkspaces = getUserWorkspaces,
        super(const WorkspaceInitial());

  final CreateWorkspaceUsecase _createWorkspace;
  final GetUserWorkspacesUsecase _getUserWorkspaces;

  StreamSubscription<List<WorkspaceEntity>>? _workspacesSubscription;

  Future<void> create({
    required String name,
    required String ownerId,
  }) async {
    emit(const WorkspaceOperationLoading());

    try {
      final workspace = await _createWorkspace(
        name: name,
        ownerId: ownerId,
      );

      emit(WorkspaceCreated(workspace));

      // Start listening after successful creation.
      watchWorkspaces(ownerId);
    } catch (error) {
      emit(WorkspaceFailure(error.toString()));
    }
  }

  void watchWorkspaces(String userId) {
    _workspacesSubscription?.cancel();

    emit(const WorkspaceLoading());

    _workspacesSubscription = _getUserWorkspaces(userId).listen(
      (workspaces) {
        emit(WorkspacesLoaded(workspaces));
      },
      onError: (error) {
        emit(WorkspaceFailure(error.toString()));
      },
    );
  }

  @override
  Future<void> close() async {
    await _workspacesSubscription?.cancel();
    return super.close();
  }
}