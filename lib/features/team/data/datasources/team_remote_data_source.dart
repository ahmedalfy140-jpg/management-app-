import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:project_management_app/features/team/data/models/workspace_member_model.dart';
import 'package:project_management_app/features/team/data/models/workspace_invitation_model.dart';
import 'package:project_management_app/features/team/domain/entities/workspace_member.dart';
import 'package:project_management_app/features/team/domain/entities/workspace_invitation.dart';

class TeamRemoteDataSource {
  TeamRemoteDataSource({
    required FirebaseFirestore firestore,
   
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _invitations =>
      _firestore.collection('workspaceInvitations');

  Stream<List<WorkspaceMemberModel>> getWorkspaceMembers(String workspaceId) {
    return _firestore
        .collection('workspaces')
        .doc(workspaceId)
        .collection('members')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((document) => WorkspaceMemberModel.fromFirestore(document))
              .toList(),
        );
  }

  Future<void> sendWorkspaceInvitation({
    required String workspaceId,
    required String invitedEmail,
    required String invitedBy,
  }) async {
    final normalizedEmail = invitedEmail.trim().toLowerCase();

    if (normalizedEmail.isEmpty) {
      throw Exception('Email cannot be empty.');
    }

    final workspaceRef = _firestore.collection('workspaces').doc(workspaceId);

    final workspaceSnapshot = await workspaceRef.get();

    if (!workspaceSnapshot.exists) {
      throw Exception('Workspace not found.');
    }

    final workspaceData = workspaceSnapshot.data()!;

    if (workspaceData['ownerId'] != invitedBy) {
      throw Exception('Only the owner can invite members.');
    }

    final existingInvitations = await _invitations
        .where('workspaceId', isEqualTo: workspaceId)
        .where('invitedEmail', isEqualTo: normalizedEmail)
        .where('status', isEqualTo: 'pending')
        .get();

    if (existingInvitations.docs.isNotEmpty) {
      throw Exception('An invitation is already pending.');
    }

    await _invitations.add({
      'workspaceId': workspaceId,
      'workspaceName': workspaceData['name'] ?? '',
      'invitedEmail': normalizedEmail,
      'invitedBy': invitedBy,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<WorkspaceInvitationModel>> getMyInvitations(String email) {
    return _invitations
        .where('invitedEmail', isEqualTo: email.trim().toLowerCase())
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) => WorkspaceInvitationModel.fromFirestore(document),
              )
              .toList(),
        );
  }

  
Future<void> acceptWorkspaceInvitation({
  required WorkspaceInvitation invitation,
  required WorkspaceMember currentUser,
}) async {
  final invitationRef = _invitations.doc(invitation.id);

  final workspaceRef = _firestore
      .collection('workspaces')
      .doc(invitation.workspaceId);

  final memberRef = workspaceRef
      .collection('members')
      .doc(currentUser.id);

  await _firestore.runTransaction((transaction) async {
    // 1. Read invitation
    final invitationSnapshot = await transaction.get(invitationRef);

    if (!invitationSnapshot.exists) {
      throw Exception('Invitation not found.');
    }

    final invitationData = invitationSnapshot.data()!;

    // 2. Validate invitation
    if (invitationData['status'] != 'pending') {
      throw Exception('This invitation is no longer pending.');
    }

    if (invitationData['workspaceId'] != invitation.workspaceId) {
      throw Exception('Invalid invitation workspace.');
    }

    if ((invitationData['invitedEmail'] as String?)
            ?.trim()
            .toLowerCase() !=
        currentUser.email.trim().toLowerCase()) {
      throw Exception('This invitation belongs to another email.');
    }

    // 3. Create member
    transaction.set(memberRef, {
      'name': currentUser.name,
      'email': currentUser.email.trim().toLowerCase(),
      'photoUrl': currentUser.photoUrl,
      'role': 'member',
      'invitationId': invitation.id,
      'joinedAt': FieldValue.serverTimestamp(),
    });

    // 4. Add user to workspace
    transaction.update(workspaceRef, {
      'memberIds': FieldValue.arrayUnion([currentUser.id]),
    });

    // 5. Mark invitation as accepted
    transaction.update(invitationRef, {
      'status': 'accepted',
      'acceptedAt': FieldValue.serverTimestamp(),
    });
  });
}

}
