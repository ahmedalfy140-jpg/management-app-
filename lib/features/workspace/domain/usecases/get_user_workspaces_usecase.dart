  import 'package:project_management_app/features/workspace/domain/entities/workspace_entity.dart';

  import '../repositories/workspace_repository.dart';

  class GetUserWorkspacesUsecase {
    const GetUserWorkspacesUsecase(this.repository);

    final WorkspaceRepository repository;

    Stream<List<WorkspaceEntity>> call(String userId) {
      return repository.getUserWorkspaces(userId);
    }
  }
