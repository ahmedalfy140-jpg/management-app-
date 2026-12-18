
import 'package:project_management_app/features/team/domain/repositories/team_repository.dart';

class AddWorkspaceMemberUsecase {
  const AddWorkspaceMemberUsecase(this.repository);

  final TeamRepository repository;

  Future<void> call({
    required String workspaceId,
    required String email,
  }) {
    return repository.addWorkspaceMember(
      workspaceId: workspaceId,
      email: email,
    );
  }
}
