import 'package:project_management_app/features/projects/domain/repo/project_repository.dart';

class DeleteProjectUsecase {
  final ProjectRepository _repository;

  DeleteProjectUsecase(this._repository);

  Future<void> call  ({required String projectId}) {
    return _repository.deleteProject(projectId: projectId);
  }


}