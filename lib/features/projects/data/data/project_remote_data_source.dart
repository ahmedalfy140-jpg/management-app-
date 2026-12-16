import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:project_management_app/features/projects/data/models/project_model.dart';

class ProjectRemoteDataSource {
  final FirebaseFirestore _firestore;

  ProjectRemoteDataSource({required FirebaseFirestore firestore})
    : _firestore = firestore;
  CollectionReference<Map<String, dynamic>> get _projects =>
      _firestore.collection('projects');
  Future<ProjectModel> createProject({
    required String workspaceId,
    required String name,
    required String description,
    required String ownerId,
  }) async {
    final document = _projects.doc();
    final projectData = {
      'workspaceId': workspaceId,
      'name': name.trim(),
      'description': description.trim(),
      'ownerId': ownerId,
      'createdAt': FieldValue.serverTimestamp(),
    };
    await document.set(projectData);
    final snapshot = await document.get();
    return ProjectModel.fromFirestore(snapshot.data()!, snapshot.id);
  }

  Stream<List<ProjectModel>> getWorkspaceProjects(String workspaceId) {
    return _projects
        .where('workspaceId', isEqualTo: workspaceId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((document) {
            return ProjectModel.fromFirestore(document.data(), document.id);
          }).toList();
        });
  }
}
