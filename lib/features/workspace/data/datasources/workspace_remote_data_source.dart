import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/workspace_model.dart';

class WorkspaceRemoteDataSource {
  WorkspaceRemoteDataSource({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _workspaces =>
      _firestore.collection('workspaces');

  Future<WorkspaceModel> createWorkspace({
    required String name,
    required String ownerId,
  }) async {
    final document = _workspaces.doc();

    final workspaceData = {
      'name': name.trim(),
      'ownerId': ownerId,
      'memberIds': [ownerId],
      'createdAt': FieldValue.serverTimestamp(),
    };

    await document.set(workspaceData);

    final snapshot = await document.get();

    return WorkspaceModel.fromFirestore(
      snapshot.data()!,
      snapshot.id,
    );
  }

  Stream<List<WorkspaceModel>> getUserWorkspaces(
    String userId,
  ) {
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
}