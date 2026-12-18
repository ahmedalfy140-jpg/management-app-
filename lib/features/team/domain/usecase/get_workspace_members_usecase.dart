import 'package:project_management_app/features/team/domain/entities/workspace_member.dart';
import 'package:project_management_app/features/team/domain/repositories/team_repository.dart';

class GetWorkspaceMembersUsecase {
  const GetWorkspaceMembersUsecase(this.repository);

  final TeamRepository repository;

  Stream<List<WorkspaceMember>> call(String workspaceId) {
    return repository.getWorkspaceMembers(workspaceId);
  }
}