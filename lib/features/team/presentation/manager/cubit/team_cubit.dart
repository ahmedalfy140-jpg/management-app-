import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project_management_app/features/team/domain/entities/workspace_member.dart';
import 'package:project_management_app/features/team/domain/usecase/get_workspace_members_usecase.dart';

import 'team_state.dart';

class TeamCubit extends Cubit<TeamState> {
  TeamCubit({
    required GetWorkspaceMembersUsecase getWorkspaceMembers,
  })  : _getWorkspaceMembers = getWorkspaceMembers,
        super(const TeamInitial());

  final GetWorkspaceMembersUsecase _getWorkspaceMembers;

  StreamSubscription<List<WorkspaceMember>>? _membersSubscription;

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

  @override
  Future<void> close() {
    _membersSubscription?.cancel();
    return super.close();
  }
}