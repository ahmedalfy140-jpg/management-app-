
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:project_management_app/features/team/data/models/workspace_member_model.dart';

class TeamRemoteDataSource {
  TeamRemoteDataSource({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;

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
}
