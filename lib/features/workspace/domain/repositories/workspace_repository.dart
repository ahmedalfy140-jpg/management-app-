import 'package:project_management_app/features/workspace/domain/entities/workspace_entity.dart';

abstract class WorkspaceRepository {
  Future<WorkspaceEntity> createWorkspace({
    required String name,
    required String ownerId,
  });

  Stream<List<WorkspaceEntity>> getUserWorkspaces(String userId);

  Future<void> deleteWorkspace({required String workspaceId});
}