
import 'package:project_management_app/features/projects/domain/entities/projects_intities.dart';
import 'package:project_management_app/features/projects/domain/repo/project_repository.dart';




class GetWorkspaceProjectsUsecase {
  const GetWorkspaceProjectsUsecase(this.repository);

  final ProjectRepository repository;

  Stream<List<Project>> call(String workspaceId) {
    return repository.getWorkspaceProjects(workspaceId);
  }
}
