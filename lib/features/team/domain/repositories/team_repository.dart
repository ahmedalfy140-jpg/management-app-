
import 'package:project_management_app/features/team/domain/entities/workspace_member.dart';

abstract class TeamRepository {
  Stream<List<WorkspaceMember>> getWorkspaceMembers(
    String workspaceId,
  );
}
