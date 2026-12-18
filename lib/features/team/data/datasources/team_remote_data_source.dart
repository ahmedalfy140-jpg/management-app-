
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:project_management_app/features/team/data/models/workspace_member_model.dart';
import 'package:project_management_app/features/team/data/models/workspace_invitation_model.dart';
import 'package:project_management_app/features/team/domain/entities/workspace_member.dart';
import 'package:project_management_app/features/team/domain/entities/workspace_invitation.dart';

class TeamRemoteDataSource {
  TeamRemoteDataSource({
    required FirebaseFirestore firestore, required Object functions,
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _invitations =>
      _firestore.collection('workspaceInvitations');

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

  Future<void> sendWorkspaceInvitation({
    required String workspaceId,
    required String invitedEmail,
    required String invitedBy,
  }) async {
    final normalizedEmail = invitedEmail.trim().toLowerCase();

    if (normalizedEmail.isEmpty) {
      throw Exception('Email cannot be empty.');
    }

    final workspaceRef =
        _firestore.collection('workspaces').doc(workspaceId);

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

  Stream<List<WorkspaceInvitationModel>> getMyInvitations(
    String email,
  ) {
    return _invitations
        .where(
          'invitedEmail',
          isEqualTo: email.trim().toLowerCase(),
        )
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) =>
                    WorkspaceInvitationModel.fromFirestore(document),
              )
              .toList(),
        );
  }

  Future<void> acceptWorkspaceInvitation({
    required WorkspaceInvitation invitation,
    required WorkspaceMember currentUser,
  }) async {
    final invitationRef = _invitations.doc(invitation.id);

    final workspaceRef =
        _firestore.collection('workspaces').doc(invitation.workspaceId);

    final memberRef =
        workspaceRef.collection('members').doc(currentUser.id);

    await _firestore.runTransaction((transaction) async {
      // Read all documents before writing.
      final invitationSnapshot =
          await transaction.get(invitationRef);

      final workspaceSnapshot =
          await transaction.get(workspaceRef);

      final memberSnapshot =
          await transaction.get(memberRef);

      if (!invitationSnapshot.exists) {
        throw Exception('Invitation not found.');
      }

      if (!workspaceSnapshot.exists) {
        throw Exception('Workspace not found.');
      }

      final invitationData = invitationSnapshot.data()!;
      final workspaceData = workspaceSnapshot.data()!;

      if (invitationData['status'] != 'pending') {
        throw Exception('This invitation is no longer pending.');
      }

      if (invitationData['workspaceId'] != invitation.workspaceId) {
        throw Exception('Invalid invitation workspace.');
      }

      if ((invitationData['invitedEmail'] as String?)
              ?.toLowerCase() !=
          currentUser.email.trim().toLowerCase()) {
        throw Exception('This invitation belongs to another email.');
      }

      if (memberSnapshot.exists) {
        throw Exception('You are already a workspace member.');
      }

      transaction.set(memberRef, {
        'name': currentUser.name,
        'email': currentUser.email,
        'photoUrl': currentUser.photoUrl,
        'role': 'member',
        'joinedAt': FieldValue.serverTimestamp(),
      });

      transaction.update(workspaceRef, {
        'memberIds': FieldValue.arrayUnion([currentUser.id]),
      });

      transaction.update(invitationRef, {
        'status': 'accepted',
        'acceptedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
