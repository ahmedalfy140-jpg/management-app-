
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:project_management_app/core/di/injection_container.dart';
import 'package:project_management_app/features/team/presentation/manager/cubit/team_cubit.dart';
import 'package:project_management_app/features/team/presentation/manager/cubit/team_state.dart';
import 'package:project_management_app/features/team/presentation/widgets/invite_member_dialog.dart';
import 'package:project_management_app/features/workspace/domain/entities/workspace_entity.dart';

class TeamMembersView extends StatelessWidget {
  const TeamMembersView({
    super.key,
    required this.workspace,
  });

  final WorkspaceEntity workspace;

  @override
  Widget build(BuildContext context) {
    final currentUser = sl<FirebaseAuth>().currentUser;

    return BlocProvider(
      create: (_) => sl<TeamCubit>()..watchMembers(workspace.id),
      child: _TeamMembersContent(
        workspace: workspace,
        currentUser: currentUser,
      ),
    );
  }
}

class _TeamMembersContent extends StatelessWidget {
  const _TeamMembersContent({
    required this.workspace,
    required this.currentUser,
  });

  final WorkspaceEntity workspace;
  final User? currentUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Team Members'),
        actions: [
          IconButton(
            tooltip: 'Invite member',
            icon: const Icon(Icons.person_add_alt_1),
            onPressed: currentUser == null
                ? null
                : () {
                    showDialog(
                      context: context,
                      builder: (_) => BlocProvider.value(
                        value: context.read<TeamCubit>(),
                        child: InviteMemberDialog(
                          workspaceId: workspace.id,
                          invitedBy: currentUser!.uid,
                        ),
                      ),
                    );
                  },
          ),
        ],
      ),
      body: BlocBuilder<TeamCubit, TeamState>(
        builder: (context, state) {
          if (state is TeamLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is TeamFailure) {
            return Center(
              child: Text(state.message),
            );
          }

          if (state is TeamLoaded) {
            if (state.members.isEmpty) {
              return const Center(
                child: Text('No team members yet.'),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.members.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final member = state.members[index];

                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: member.photoUrl != null &&
                            member.photoUrl!.isNotEmpty
                        ? NetworkImage(member.photoUrl!)
                        : null,
                    child: member.photoUrl == null ||
                            member.photoUrl!.isEmpty
                        ? Text(
                            member.name.isNotEmpty
                                ? member.name[0].toUpperCase()
                                : '?',
                          )
                        : null,
                  ),
                  title: Text(member.name),
                  subtitle: Text(member.email),
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
