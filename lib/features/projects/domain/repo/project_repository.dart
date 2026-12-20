


import 'package:project_management_app/features/projects/domain/entities/projects_intities.dart';

abstract class ProjectRepository {
  Future<Project> createProject({
    required String workspaceId,
    required String name,
    required String description,
    required String ownerId,
  });

  Stream<List<Project>> getWorkspaceProjects(
    String workspaceId,
  );
  Future<void> deleteProject({required String projectId}
    
  );
}
