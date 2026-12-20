import 'package:project_management_app/features/workspace/domain/entities/workspace_entity.dart';

import '../../domain/repositories/workspace_repository.dart';
import '../datasources/workspace_remote_data_source.dart';

class WorkspaceRepositoryImpl implements WorkspaceRepository {
  WorkspaceRepositoryImpl({
    required WorkspaceRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final WorkspaceRemoteDataSource _remoteDataSource;

  @override
  Future<WorkspaceEntity> createWorkspace({
    required String name,
    required String ownerId,
  }) {
    return _remoteDataSource.createWorkspace(
      name: name,
      ownerId: ownerId,
    );
  }

  @override
  Stream<List<WorkspaceEntity>> getUserWorkspaces(String userId) {
    return _remoteDataSource.getUserWorkspaces(userId);
  }

  @override
  Future<void> deleteWorkspace({required String workspaceId}) {
    return _remoteDataSource.deleteWorkspace(
      workspaceId: workspaceId,
    );
  }
}