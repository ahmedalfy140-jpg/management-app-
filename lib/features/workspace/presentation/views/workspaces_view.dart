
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
  const WorkspacesView({
    super.key,
    this.embedded = false,
  });

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<WorkspaceCubit>(),
      child: _WorkspacesContent(embedded: embedded),
    );
  }
}

class _WorkspacesContent extends StatefulWidget {
  const _WorkspacesContent({
    required this.embedded,
  });

  final bool embedded;

  @override
  State<_WorkspacesContent> createState() =>
      _WorkspacesContentState();
}

class _WorkspacesContentState extends State<_WorkspacesContent> {
  final Set<String> _deletingWorkspaceIds = {};

  @override
  void initState() {
    super.initState();

    final sessionState = sl<AuthSessionCubit>().state;

    if (sessionState is SessionAuthenticated) {
      context.read<WorkspaceCubit>().watchWorkspaces(
            sessionState.user.id,
          );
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

  Future<void> _confirmDeleteWorkspace({
    required String workspaceId,
    required String workspaceName,
  }) async {
    if (_deletingWorkspaceIds.contains(workspaceId)) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Workspace?'),
          content: Text(
            'Are you sure you want to delete "$workspaceName"?\n\n'
            'All projects, tasks, comments, replies, members, '
            'and invitations inside this workspace will be deleted.\n\n'
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      _deletingWorkspaceIds.add(workspaceId);
    });

    try {
      await context.read<WorkspaceCubit>().deleteWorkspace(
            workspaceId: workspaceId,
          );
    } finally {
      if (mounted) {
        setState(() {
          _deletingWorkspaceIds.remove(workspaceId);
        });
      }
    }
  }

  Widget _buildWorkspaceContent() {
    return BlocConsumer<WorkspaceCubit, WorkspaceState>(
      listener: (context, state) {
        if (state is WorkspaceFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }

        if (state is WorkspaceCreated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Workspace created successfully!'),
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is WorkspaceLoading ||
            state is WorkspaceInitial ||
            state is WorkspaceOperationLoading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (state is WorkspaceFailure) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(state.message),
            ),
          );
        }

        if (state is WorkspacesLoaded) {
          if (state.workspaces.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No workspaces yet.\nCreate your first workspace!',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final sessionState = sl<AuthSessionCubit>().state;

          return ListView.separated(
            shrinkWrap: widget.embedded,
            physics: widget.embedded
                ? const NeverScrollableScrollPhysics()
                : null,
            padding: const EdgeInsets.all(16),
            itemCount: state.workspaces.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final workspace = state.workspaces[index];

              final canDelete =
                  sessionState is SessionAuthenticated &&
                  sessionState.user.id == workspace.ownerId;

              return WorkspaceCard(
                workspace: workspace,
                isDeleting: _deletingWorkspaceIds.contains(
                  workspace.id,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProjectsView(
                        workspace: workspace,
                      ),
                    ),
                  );
                },
                onTeamTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TeamMembersView(
                        workspace: workspace,
                      ),
                    ),
                  );
                },
                onDelete: canDelete
                    ? () => _confirmDeleteWorkspace(
                          workspaceId: workspace.id,
                          workspaceName: workspace.name,
                        )
                    : null,
              );
            },
          );
        }

        if (state is WorkspaceCreated) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = _buildWorkspaceContent();

    if (widget.embedded) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'My Workspaces',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _showCreateWorkspaceDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('New Workspace'),
                ),
              ],
            ),
          ),
          content,
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Workspaces'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateWorkspaceDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Workspace'),
      ),
      body: content,
    );
  }
}
