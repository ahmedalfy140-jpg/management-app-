
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:project_management_app/features/team/domain/entities/workspace_invitation.dart';

class WorkspaceInvitationModel extends WorkspaceInvitation {
  const WorkspaceInvitationModel({
    required super.id,
    required super.workspaceId,
    required super.workspaceName,
    required super.invitedEmail,
    required super.invitedBy,
    required super.createdAt,
  });

  factory WorkspaceInvitationModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data() ?? {};

    return WorkspaceInvitationModel(
      id: document.id,
      workspaceId: data['workspaceId'] as String? ?? '',
      workspaceName: data['workspaceName'] as String? ?? '',
      invitedEmail: data['invitedEmail'] as String? ?? '',
      invitedBy: data['invitedBy'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'workspaceId': workspaceId,
      'workspaceName': workspaceName,
      'invitedEmail': invitedEmail,
      'invitedBy': invitedBy,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
