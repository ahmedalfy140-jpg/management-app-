
import 'package:equatable/equatable.dart';

class WorkspaceInvitation extends Equatable {
  const WorkspaceInvitation({
    required this.id,
    required this.workspaceId,
    required this.workspaceName,
    required this.invitedEmail,
    required this.invitedBy,
    required this.createdAt,
  });

  final String id;
  final String workspaceId;
  final String workspaceName;
  final String invitedEmail;
  final String invitedBy;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
        id,
        workspaceId,
        workspaceName,
        invitedEmail,
        invitedBy,
        createdAt,
      ];
}
