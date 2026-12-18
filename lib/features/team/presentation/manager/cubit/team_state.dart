
import 'package:equatable/equatable.dart';

import 'package:project_management_app/features/team/domain/entities/workspace_member.dart';
import 'package:project_management_app/features/team/domain/entities/workspace_invitation.dart';

abstract class TeamState extends Equatable {
  const TeamState();

  @override
  List<Object?> get props => [];
}

class TeamInitial extends TeamState {
  const TeamInitial();
}

// Members

class TeamLoading extends TeamState {
  const TeamLoading();
}

class TeamLoaded extends TeamState {
  const TeamLoaded(this.members);

  final List<WorkspaceMember> members;

  @override
  List<Object?> get props => [members];
}

// Invitations

class InvitationsLoading extends TeamState {
  const InvitationsLoading();
}

class InvitationsLoaded extends TeamState {
  const InvitationsLoaded(this.invitations);

  final List<WorkspaceInvitation> invitations;

  @override
  List<Object?> get props => [invitations];
}

// Operations

class TeamOperationLoading extends TeamState {
  const TeamOperationLoading();
}

class InvitationSent extends TeamState {
  const InvitationSent();
}

class InvitationAccepted extends TeamState {
  const InvitationAccepted();
}

// Errors

class TeamFailure extends TeamState {
  const TeamFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
