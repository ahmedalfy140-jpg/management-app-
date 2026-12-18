
import 'package:project_management_app/features/team/domain/entities/workspace_invitation.dart';
import 'package:project_management_app/features/team/domain/repositories/team_repository.dart';

class GetMyInvitationsUsecase {
  const GetMyInvitationsUsecase(this.repository);

  final TeamRepository repository;

  Stream<List<WorkspaceInvitation>> call(String email) {
    return repository.getMyInvitations(email);
  }
}
