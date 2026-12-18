
import 'package:project_management_app/features/team/data/datasources/team_remote_data_source.dart';
import 'package:project_management_app/features/team/domain/entities/workspace_member.dart';
import 'package:project_management_app/features/team/domain/repositories/team_repository.dart';

class TeamRepositoryImpl implements TeamRepository {
  TeamRepositoryImpl({
    required this.remoteDataSource,
  });

  final TeamRemoteDataSource remoteDataSource;

  @override
  Stream<List<WorkspaceMember>> getWorkspaceMembers(
    String workspaceId,
  ) {
    return remoteDataSource.getWorkspaceMembers(workspaceId);
  }

  @override
Future<void> addWorkspaceMember({
  required String workspaceId,
  required String email,
}) {
  return remoteDataSource.addWorkspaceMember(
    workspaceId: workspaceId,
    email: email,
  );
}
}
