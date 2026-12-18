
import 'package:project_management_app/features/team/domain/repositories/team_repository.dart';

class SendWorkspaceInvitationUsecase {
  const SendWorkspaceInvitationUsecase(this.repository);

  final TeamRepository repository;

  Future<void> call({
    required String workspaceId,
    required String invitedEmail,
    required String invitedBy,
  }) {
    return repository.sendWorkspaceInvitation(
      workspaceId: workspaceId,
      invitedEmail: invitedEmail,
      invitedBy: invitedBy,
    );
  }
}
