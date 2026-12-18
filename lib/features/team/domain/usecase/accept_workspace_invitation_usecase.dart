
import 'package:project_management_app/features/team/domain/entities/workspace_invitation.dart';
import 'package:project_management_app/features/team/domain/entities/workspace_member.dart';
import 'package:project_management_app/features/team/domain/repositories/team_repository.dart';

class AcceptWorkspaceInvitationUsecase {
  const AcceptWorkspaceInvitationUsecase(this.repository);

  final TeamRepository repository;

  Future<void> call({
    required WorkspaceInvitation invitation,
    required WorkspaceMember currentUser,
  }) {
    return repository.acceptWorkspaceInvitation(
      invitation: invitation,
      currentUser: currentUser,
    );
  }
}
