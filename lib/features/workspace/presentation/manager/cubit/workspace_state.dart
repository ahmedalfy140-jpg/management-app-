import 'package:equatable/equatable.dart';
import 'package:project_management_app/features/workspace/domain/entities/workspace_entity.dart';



abstract class WorkspaceState extends Equatable {
  const WorkspaceState();

  @override
  List<Object?> get props => [];
}

class WorkspaceInitial extends WorkspaceState {
  const WorkspaceInitial();
}

class WorkspaceLoading extends WorkspaceState {
  const WorkspaceLoading();
}

class WorkspaceOperationLoading extends WorkspaceState {
  const WorkspaceOperationLoading();
}

class WorkspacesLoaded extends WorkspaceState {
  const WorkspacesLoaded(this.workspaces);

  final List<WorkspaceEntity> workspaces;

  @override
  List<Object?> get props => [workspaces];
}

class WorkspaceCreated extends WorkspaceState {
  const WorkspaceCreated(this.workspace);

  final WorkspaceEntity workspace;

  @override
  List<Object?> get props => [workspace];
}

class WorkspaceFailure extends WorkspaceState {
  const WorkspaceFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}