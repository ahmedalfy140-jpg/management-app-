
import 'package:project_management_app/features/workspace/domain/entities/workspace_entity.dart';

import '../repositories/workspace_repository.dart';

class CreateWorkspaceUsecase {
  const CreateWorkspaceUsecase(this.repository);

  final WorkspaceRepository repository;

  Future<WorkspaceEntity> call({
    required String name,
    required String ownerId,
  }) {
    return repository.createWorkspace(
      name: name,
      ownerId: ownerId,
    );
  }
}