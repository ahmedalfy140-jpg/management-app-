
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:project_management_app/core/di/injection_container.dart';

import 'package:project_management_app/features/auth/presentation/manager/cubit/auth_session_cubit.dart';
import 'package:project_management_app/features/auth/presentation/manager/cubit/auth_session_state.dart';

import 'package:project_management_app/features/team/domain/entities/workspace_member.dart';
import 'package:project_management_app/features/team/presentation/manager/cubit/team_cubit.dart';
import 'package:project_management_app/features/team/presentation/manager/cubit/team_state.dart';

class MyInvitationsView extends StatelessWidget {
  const MyInvitationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthSessionCubit, AuthSessionState>(
      bloc: sl<AuthSessionCubit>(),
      builder: (context, authState) {
        if (authState is! SessionAuthenticated) {
          return Scaffold(
            appBar: AppBar(title: const Text('My Invitations')),
            body: const Center(
              child: Text('Please login first.'),
            ),
          );
        }

        final user = authState.user;

        final currentUser = WorkspaceMember(
          id: user.id,
          name: user.name,
          email: user.email,
          photoUrl: user.photoUrl,
        );

        return BlocProvider(
          create: (_) => sl<TeamCubit>()
            ..watchMyInvitations(user.email),
          child: _InvitationsContent(
            currentUser: currentUser,
          ),
        );
      },
    );
  }
}

class _InvitationsContent extends StatelessWidget {
  const _InvitationsContent({
    required this.currentUser,
  });

  final WorkspaceMember currentUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Invitations'),
      ),
      body: BlocConsumer<TeamCubit, TeamState>(
        listener: (context, state) {
          if (state is InvitationAccepted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Invitation accepted successfully!'),
              ),
            );
          }

          if (state is TeamFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          if (state is InvitationsLoading ||
              state is TeamOperationLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is TeamFailure) {
            return Center(
              child: Text(state.message),
            );
          }

          if (state is InvitationsLoaded) {
            if (state.invitations.isEmpty) {
              return const Center(
                child: Text('No invitations yet.'),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.invitations.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final invitation = state.invitations[index];

                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: const CircleAvatar(
                      child: Icon(Icons.group_outlined),
                    ),
                    title: Text(invitation.workspaceName),
                    subtitle: Text(
                      'Invited by: ${invitation.invitedBy}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            context.read<TeamCubit>().acceptInvitation(
                                  invitation: invitation,
                                  currentUser: currentUser,
                                );
                          },
                          child: const Text('Accept'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }

          return const Center(
            child: CircularProgressIndicator(),
          );
        },
      ),
    );
  }
}
