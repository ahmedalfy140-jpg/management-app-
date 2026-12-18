
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project_management_app/core/di/injection_container.dart';
import 'package:project_management_app/features/team/presentation/manager/cubit/team_cubit.dart';
import 'package:project_management_app/features/team/presentation/manager/cubit/team_state.dart';
import 'package:project_management_app/features/workspace/domain/entities/workspace_entity.dart';

class TeamMembersView extends StatelessWidget {
  const TeamMembersView({
    super.key,
    required this.workspace,
  });

  final WorkspaceEntity workspace;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TeamCubit>()..watchMembers(workspace.id),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Team Members'),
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
      ),
    );
  }
}
