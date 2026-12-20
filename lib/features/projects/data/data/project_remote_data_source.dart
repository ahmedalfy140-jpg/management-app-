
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
        return ProjectModel.fromFirestore(
          document.data(),
          document.id,
        );
      }).toList();
    });
  }

// Future<void> deleteProject({
//   required String projectId,
// }) async {
//   // 1. Get project data
//   final projectSnapshot = await _projects.doc(projectId).get();

//   if (!projectSnapshot.exists) {
//     throw Exception('Project not found');
//   }

//   final projectData = projectSnapshot.data()!;
//   final workspaceId = projectData['workspaceId'] as String;

//   // 2. Get tasks belonging to this project and workspace
//   final tasksSnapshot = await _firestore
//       .collection('tasks')
//       .where('projectId', isEqualTo: projectId)
//       .where('workspaceId', isEqualTo: workspaceId)
//       .get();

//   // 3. Delete comments, replies, and tasks
//   for (final taskDocument in tasksSnapshot.docs) {
//     final commentsSnapshot =
//         await taskDocument.reference.collection('comments').get();

//     for (final commentDocument in commentsSnapshot.docs) {
//       final repliesSnapshot =
//           await commentDocument.reference.collection('replies').get();

//       // Delete replies first
//       for (final replyDocument in repliesSnapshot.docs) {
//         await replyDocument.reference.delete();
//       }

//       // Delete comment
//       await commentDocument.reference.delete();
//     }

//     // Delete task
//     await taskDocument.reference.delete();
//   }

//   // 4. Delete project last
//   await _projects.doc(projectId).delete();
// }



Future<void> deleteProject({
  required String projectId,
}) async {
  String currentStep = 'Getting project';

  try {
    // 1. Get project
    final projectSnapshot = await _projects.doc(projectId).get();

    if (!projectSnapshot.exists) {
      throw Exception('Project not found');
    }

    final projectData = projectSnapshot.data()!;
    final workspaceId = projectData['workspaceId'] as String;

    // 2. Get tasks
    currentStep = 'Getting project tasks';

    final tasksSnapshot = await _firestore
        .collection('tasks')
        .where('projectId', isEqualTo: projectId)
        .where('workspaceId', isEqualTo: workspaceId)
        .get();

    // 3. Delete task-related data
    for (final taskDocument in tasksSnapshot.docs) {
      currentStep = 'Getting comments for task ${taskDocument.id}';

      final commentsSnapshot =
          await taskDocument.reference.collection('comments').get();

      for (final commentDocument in commentsSnapshot.docs) {
        currentStep = 'Getting replies for comment ${commentDocument.id}';

        final repliesSnapshot =
            await commentDocument.reference.collection('replies').get();

        for (final replyDocument in repliesSnapshot.docs) {
          currentStep = 'Deleting reply ${replyDocument.id}';
          await replyDocument.reference.delete();
        }

        currentStep = 'Deleting comment ${commentDocument.id}';
        await commentDocument.reference.delete();
      }

      currentStep = 'Deleting task ${taskDocument.id}';
      await taskDocument.reference.delete();
    }

    // 4. Delete project
    currentStep = 'Deleting project $projectId';
    await _projects.doc(projectId).delete();

  } catch (error, stackTrace) {
    print('DELETE PROJECT FAILED AT: $currentStep');
    print('ERROR: $error');
    print('STACK TRACE: $stackTrace');

    rethrow;
  }
}


}
