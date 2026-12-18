
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:project_management_app/features/team/data/models/workspace_member_model.dart';

class TeamRemoteDataSource {
  TeamRemoteDataSource({
    required FirebaseFirestore firestore,
    required FirebaseFunctions functions,
  }) : _firestore = firestore,
       _functions = functions;

  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  Stream<List<WorkspaceMemberModel>> getWorkspaceMembers(
    String workspaceId,
  ) {
    return _firestore
        .collection('workspaces')
        .doc(workspaceId)
        .collection('members')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) =>
                    WorkspaceMemberModel.fromFirestore(document),
              )
              .toList(),
        );
  }

  Future<void> addWorkspaceMember({
    required String workspaceId,
    required String email,
  }) async {
    final callable = _functions.httpsCallable(
      'addWorkspaceMember',
    );

    await callable.call({
      'workspaceId': workspaceId,
      'email': email.trim().toLowerCase(),
    });
  }
}
