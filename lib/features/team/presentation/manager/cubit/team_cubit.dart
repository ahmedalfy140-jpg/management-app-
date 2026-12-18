
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:project_management_app/features/team/domain/entities/workspace_member.dart';
import 'package:project_management_app/features/team/domain/entities/workspace_invitation.dart';

import 'package:project_management_app/features/team/domain/usecase/get_workspace_members_usecase.dart';
import 'package:project_management_app/features/team/domain/usecase/add_workspace_member_usecase.dart';
import 'package:project_management_app/features/team/domain/usecase/get_my_invitations_usecase.dart';
import 'package:project_management_app/features/team/domain/usecase/accept_workspace_invitation_usecase.dart';

import 'team_state.dart';

class TeamCubit extends Cubit<TeamState> {
  TeamCubit({
    required GetWorkspaceMembersUsecase getWorkspaceMembers,
    required AddWorkspaceMemberUsecase addWorkspaceMember,
    required GetMyInvitationsUsecase getMyInvitations,
    required AcceptWorkspaceInvitationUsecase acceptWorkspaceInvitation,
  })  : _getWorkspaceMembers = getWorkspaceMembers,
        _addWorkspaceMember = addWorkspaceMember,
        _getMyInvitations = getMyInvitations,
        _acceptWorkspaceInvitation = acceptWorkspaceInvitation,
        super(const TeamInitial());

  final GetWorkspaceMembersUsecase _getWorkspaceMembers;
  final AddWorkspaceMemberUsecase _addWorkspaceMember;
  final GetMyInvitationsUsecase _getMyInvitations;
  final AcceptWorkspaceInvitationUsecase _acceptWorkspaceInvitation;

  StreamSubscription<List<WorkspaceMember>>? _membersSubscription;
  StreamSubscription<List<WorkspaceInvitation>>? _invitationsSubscription;

  // Watch workspace members
  void watchMembers(String workspaceId) {
    emit(const TeamLoading());

    _membersSubscription?.cancel();

    _membersSubscription = _getWorkspaceMembers(workspaceId).listen(
      (members) {
        emit(TeamLoaded(members));
      },
      onError: (error) {
        emit(TeamFailure(error.toString()));
      },
    );
  }

  // Send invitation
  Future<void> sendInvitation({
    required String workspaceId,
    required String email,
    required String invitedBy,
  }) async {
    emit(const TeamOperationLoading());

    try {
      await _addWorkspaceMember(
        workspaceId: workspaceId,
        email: email,
        invitedBy: invitedBy,
      );

      emit(const InvitationSent());
    } catch (error) {
      emit(TeamFailure(error.toString()));
    }
  }

  // Watch current user's invitations
  void watchMyInvitations(String email) {
    emit(const InvitationsLoading());

    _invitationsSubscription?.cancel();

    _invitationsSubscription = _getMyInvitations(email).listen(
      (invitations) {
        emit(InvitationsLoaded(invitations));
      },
      onError: (error) {
        emit(TeamFailure(error.toString()));
      },
    );
  }

  // Accept invitation
  Future<void> acceptInvitation({
    required WorkspaceInvitation invitation,
    required WorkspaceMember currentUser,
  }) async {
    emit(const TeamOperationLoading());

    try {
      await _acceptWorkspaceInvitation(
        invitation: invitation,
        currentUser: currentUser,
      );

      emit(const InvitationAccepted());
    } catch (error) {
      emit(TeamFailure(error.toString()));
    }
  }

  @override
  Future<void> close() async {
    await _membersSubscription?.cancel();
    await _invitationsSubscription?.cancel();

    return super.close();
  }
}
