
import 'package:project_management_app/features/team/data/datasources/team_remote_data_source.dart';
import 'package:project_management_app/features/team/domain/entities/workspace_member.dart';
import 'package:project_management_app/features/team/domain/entities/workspace_invitation.dart';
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
  Future<void> sendWorkspaceInvitation({
    required String workspaceId,
    required String invitedEmail,
    required String invitedBy,
  }) {
    return remoteDataSource.sendWorkspaceInvitation(
      workspaceId: workspaceId,
      invitedEmail: invitedEmail,
      invitedBy: invitedBy,
    );
  }

  @override
  Stream<List<WorkspaceInvitation>> getMyInvitations(
    String email,
  ) {
    return remoteDataSource.getMyInvitations(email);
  }

  @override
  Future<void> acceptWorkspaceInvitation({
    required WorkspaceInvitation invitation,
    required WorkspaceMember currentUser,
  }) {
    return remoteDataSource.acceptWorkspaceInvitation(
      invitation: invitation,
      currentUser: currentUser,
    );
  }
}
