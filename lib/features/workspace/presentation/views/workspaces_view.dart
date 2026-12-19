import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project_management_app/core/di/injection_container.dart';
import 'package:project_management_app/features/auth/presentation/manager/cubit/auth_session_cubit.dart';
import 'package:project_management_app/features/auth/presentation/manager/cubit/auth_session_state.dart';
import 'package:project_management_app/features/projects/presentation/views/projects_view.dart';
import 'package:project_management_app/features/team/presentation/views/team_members_view.dart';
import 'package:project_management_app/features/workspace/presentation/manager/cubit/workspace_cubit.dart';
import 'package:project_management_app/features/workspace/presentation/manager/cubit/workspace_state.dart';
import 'package:project_management_app/features/workspace/presentation/widgets/create_workspace_dialog.dart';
import 'package:project_management_app/features/workspace/presentation/widgets/workspace_card.dart';

class WorkspacesView extends StatelessWidget {
  const WorkspacesView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<WorkspaceCubit>(),
      child: const _WorkspacesContent(),
    );
  }
}

class _WorkspacesContent extends StatefulWidget {
  const _WorkspacesContent();

  @override
  State<_WorkspacesContent> createState() => _WorkspacesContentState();
}

class _WorkspacesContentState extends State<_WorkspacesContent> {
  @override
  void initState() {
    super.initState();

    final sessionState = sl<AuthSessionCubit>().state;

    if (sessionState is SessionAuthenticated) {
      context.read<WorkspaceCubit>().watchWorkspaces(sessionState.user.id);
    }
  }

  Future<void> _showCreateWorkspaceDialog() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const CreateWorkspaceDialog(),
    );

    if (!mounted || name == null) return;

    final sessionState = sl<AuthSessionCubit>().state;

    if (sessionState is! SessionAuthenticated) return;

    await context.read<WorkspaceCubit>().create(
      name: name,
      ownerId: sessionState.user.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Workspaces')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateWorkspaceDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Workspace'),
      ),
      body: BlocConsumer<WorkspaceCubit, WorkspaceState>(
        listener: (context, state) {
          if (state is WorkspaceFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }

          if (state is WorkspaceCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Workspace created successfully!')),
            );
          }
        },
        builder: (context, state) {
          if (state is WorkspaceLoading ||
              state is WorkspaceInitial ||
              state is WorkspaceOperationLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is WorkspaceFailure) {
            return Center(child: Text(state.message));
          }

          if (state is WorkspacesLoaded) {
            if (state.workspaces.isEmpty) {
              return const Center(
                child: Text(
                  'No workspaces yet.\nCreate your first workspace!',
                  textAlign: TextAlign.center,
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.workspaces.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final workspace = state.workspaces[index];

                return WorkspaceCard(
                  workspace: workspace,
                  onTap: () {
                    // We'll navigate to workspace details later.
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProjectsView(workspace: workspace),
                      ),
                    );
                  },

                  onTeamTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TeamMembersView(workspace: workspace),
                      ),
                    );
                  },
                );
              },
            );
          }

          if (state is WorkspaceCreated) {
            return const Center(child: CircularProgressIndicator());
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
