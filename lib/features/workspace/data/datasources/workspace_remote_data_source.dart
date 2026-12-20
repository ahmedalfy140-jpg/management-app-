
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/workspace_model.dart';

class WorkspaceRemoteDataSource {
  WorkspaceRemoteDataSource({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _workspaces =>
      _firestore.collection('workspaces');

  Future<WorkspaceModel> createWorkspace({
    required String name,
    required String ownerId,
  }) async {
    final workspaceRef = _workspaces.doc();

    final userSnapshot =
        await _firestore.collection('users').doc(ownerId).get();

    if (!userSnapshot.exists) {
      throw Exception('User profile not found');
    }

    final userData = userSnapshot.data()!;
    final batch = _firestore.batch();

    batch.set(workspaceRef, {
      'name': name.trim(),
      'ownerId': ownerId,
      'memberIds': [ownerId],
      'createdAt': FieldValue.serverTimestamp(),
    });

    batch.set(
      workspaceRef.collection('members').doc(ownerId),
      {
        'name': userData['name'] ?? '',
        'email': userData['email'] ?? '',
        'photoUrl': userData['photoUrl'],
        'role': 'owner',
        'joinedAt': FieldValue.serverTimestamp(),
      },
    );

    await batch.commit();

    final snapshot = await workspaceRef.get();

    return WorkspaceModel.fromFirestore(
      snapshot.data()!,
      snapshot.id,
    );
  }

  Stream<List<WorkspaceModel>> getUserWorkspaces(String userId) {
    return _workspaces
        .where('memberIds', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((document) {
        return WorkspaceModel.fromFirestore(
          document.data(),
          document.id,
        );
      }).toList();
    });
  }

  // Delete Workspace and all related data.
  Future<void> deleteWorkspace({
    required String workspaceId,
  }) async {
    final workspaceRef = _workspaces.doc(workspaceId);

    // 1. Check workspace exists.
    final workspaceSnapshot = await workspaceRef.get();

    if (!workspaceSnapshot.exists) {
      throw Exception('Workspace not found');
    }

    // 2. Get all projects in this workspace.
    final projectsSnapshot = await _firestore
        .collection('projects')
        .where('workspaceId', isEqualTo: workspaceId)
        .get();

    final documentsToDelete = <DocumentReference<Map<String, dynamic>>>[];

    // 3. Delete tasks, comments and replies for every project.
    for (final projectDoc in projectsSnapshot.docs) {
      final tasksSnapshot = await _firestore
          .collection('tasks')
          .where('projectId', isEqualTo: projectDoc.id)
          .where('workspaceId', isEqualTo: workspaceId)
          .get();

      for (final taskDoc in tasksSnapshot.docs) {
        final commentsSnapshot =
            await taskDoc.reference.collection('comments').get();

        for (final commentDoc in commentsSnapshot.docs) {
          final repliesSnapshot =
              await commentDoc.reference.collection('replies').get();

          for (final replyDoc in repliesSnapshot.docs) {
            documentsToDelete.add(replyDoc.reference);
          }

          documentsToDelete.add(commentDoc.reference);
        }

        documentsToDelete.add(taskDoc.reference);
      }

      // Delete project after its tasks.
      documentsToDelete.add(projectDoc.reference);
    }

    // 4. Delete workspace members.
    final membersSnapshot =
        await workspaceRef.collection('members').get();

    for (final memberDoc in membersSnapshot.docs) {
      documentsToDelete.add(memberDoc.reference);
    }

    // 5. Delete workspace invitations.
    final invitationsSnapshot = await _firestore
        .collection('workspaceInvitations')
        .where('workspaceId', isEqualTo: workspaceId)
        .get();

    for (final invitationDoc in invitationsSnapshot.docs) {
      documentsToDelete.add(invitationDoc.reference);
    }

    // 6. Delete documents in chunks of 499.
    await _deleteDocumentsInChunks(documentsToDelete);

    // 7. Delete workspace document last.
    await workspaceRef.delete();
  }

  Future<void> _deleteDocumentsInChunks(
    List<DocumentReference<Map<String, dynamic>>> documents,
  ) async {
    for (var i = 0; i < documents.length; i += 499) {
      final end = (i + 499 < documents.length)
          ? i + 499
          : documents.length;

      final batch = _firestore.batch();

      for (final document in documents.sublist(i, end)) {
        batch.delete(document);
      }

      await batch.commit();
    }
  }
}
