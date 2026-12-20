import 'package:project_management_app/features/workspace/domain/repositories/workspace_repository.dart';

class DeleteWorkspaceUsecase {
  final WorkspaceRepository repository;

  DeleteWorkspaceUsecase(this.repository);

  Future<void> call({required String workspaceId}) {
    return repository.deleteWorkspace(workspaceId: workspaceId);
  }
}