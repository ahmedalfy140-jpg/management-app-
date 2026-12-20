import 'package:project_management_app/features/projects/data/data/project_remote_data_source.dart';
import 'package:project_management_app/features/projects/domain/entities/projects_intities.dart';
import 'package:project_management_app/features/projects/domain/repo/project_repository.dart';

class ProjectRepositoryImpl extends ProjectRepository {
  ProjectRepositoryImpl({required ProjectRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  final ProjectRemoteDataSource _remoteDataSource;

  @override
  Future<Project> createProject({
    required String workspaceId,
    required String name,
    required String description,
    required String ownerId,
  }) {
    return _remoteDataSource.createProject(
      workspaceId: workspaceId,
      name: name,
      description: description,
      ownerId: ownerId,
    );
  }

  @override
  Stream<List<Project>> getWorkspaceProjects(String workspaceId) {
    return _remoteDataSource.getWorkspaceProjects(workspaceId);
  }

  @override
  Future<void> deleteProject({required String projectId}) {
    return _remoteDataSource.deleteProject(projectId: projectId);
  }
}
