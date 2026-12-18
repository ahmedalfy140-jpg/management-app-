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
  final workspaceRef = _firestore.collection('workspaces').doc();

  final userSnapshot = await _firestore
      .collection('users')
      .doc(ownerId)
      .get();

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

  // Read the created workspace.
  final workspaceSnapshot = await workspaceRef.get();


  return WorkspaceModel.fromFirestore(
  workspaceSnapshot.data()!,
  workspaceSnapshot.id,
);
}



  // Future<WorkspaceModel> createWorkspace({
  //   required String name,
  //   required String ownerId,
  // }) async {
  //   final document = _workspaces.doc();

  //   final workspaceData = {
  //     'name': name.trim(),
  //     'ownerId': ownerId,
  //     'memberIds': [ownerId],
  //     'createdAt': FieldValue.serverTimestamp(),
  //   };

  //   await document.set(workspaceData);

  //   final snapshot = await document.get();

  //   return WorkspaceModel.fromFirestore(snapshot.data()!, snapshot.id);
  // }

  Stream<List<WorkspaceModel>> getUserWorkspaces(String userId) {
    return _workspaces
        .where('memberIds', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((document) {
            return WorkspaceModel.fromFirestore(document.data(), document.id);
          }).toList();
        });
  }
}
