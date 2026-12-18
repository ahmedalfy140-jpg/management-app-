
import 'package:project_management_app/features/team/domain/entities/workspace_member.dart';
import 'package:project_management_app/features/team/domain/entities/workspace_invitation.dart';

abstract class TeamRepository {
  // Get workspace members
  Stream<List<WorkspaceMember>> getWorkspaceMembers(
    String workspaceId,
  );

  // Send invitation
  Future<void> sendWorkspaceInvitation({
    required String workspaceId,
    required String invitedEmail,
    required String invitedBy,
  });

  // Get invitations for current user
  Stream<List<WorkspaceInvitation>> getMyInvitations(
    String email,
  );

  // Accept invitation
  Future<void> acceptWorkspaceInvitation({
    required WorkspaceInvitation invitation,
    required WorkspaceMember currentUser,
  });
}
