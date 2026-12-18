import 'package:project_management_app/features/team/domain/usecase/send_workspace_invitation_usecase.dart';


class AddWorkspaceMemberUsecase {
  const AddWorkspaceMemberUsecase(this._sendInvitation);

  final SendWorkspaceInvitationUsecase _sendInvitation;

  Future<void> call({
    required String workspaceId,
    required String email,
    required String invitedBy,
  }) {
    return _sendInvitation(
      workspaceId: workspaceId,
      invitedEmail: email,
      invitedBy: invitedBy,
    );
  }
}