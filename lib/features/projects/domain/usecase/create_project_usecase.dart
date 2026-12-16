
import 'package:project_management_app/features/projects/domain/entities/projects_intities.dart';
import 'package:project_management_app/features/projects/domain/repo/project_repository.dart';



class CreateProjectUsecase {
  const CreateProjectUsecase(this.repository);

  final ProjectRepository repository;

  Future<Project> call({
    required String workspaceId,
    required String name,
    required String description,
    required String ownerId,
  }) {
    return repository.createProject(
      workspaceId: workspaceId,
      name: name,
      description: description,
      ownerId: ownerId,
    );
  }
}
