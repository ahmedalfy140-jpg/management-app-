
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:project_management_app/core/di/injection_container.dart';

import 'package:project_management_app/features/auth/presentation/manager/cubit/auth_session_cubit.dart';
import 'package:project_management_app/features/auth/presentation/manager/cubit/auth_session_state.dart';

import 'package:project_management_app/features/projects/domain/entities/projects_intities.dart';
import 'package:project_management_app/features/projects/presentation/manager/cubit/project_cubit.dart';
import 'package:project_management_app/features/projects/presentation/manager/cubit/project_state.dart';
import 'package:project_management_app/features/projects/presentation/widgets/create_project_dialog.dart';
import 'package:project_management_app/features/projects/presentation/widgets/project_card.dart';

import 'package:project_management_app/features/tasks/presentation/views/task_view.dart';
import 'package:project_management_app/features/workspace/domain/entities/workspace_entity.dart';

class ProjectsView extends StatelessWidget {
  const ProjectsView({
    super.key,
    required this.workspace,
  });

  final WorkspaceEntity workspace;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProjectCubit>()..watchProjects(workspace.id),
      child: _ProjectsContent(workspace: workspace),
    );
  }
}

class _ProjectsContent extends StatefulWidget {
  const _ProjectsContent({
    required this.workspace,
  });

  final WorkspaceEntity workspace;

  @override
  State<_ProjectsContent> createState() => _ProjectsContentState();
}

class _ProjectsContentState extends State<_ProjectsContent> {

  // =========================
  // Create Project
  // =========================

  Future<void> _showCreateProjectDialog() async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const CreateProjectDialog(),
    );

    if (!mounted || result == null) return;

    final sessionState = sl<AuthSessionCubit>().state;

    if (sessionState is! SessionAuthenticated) return;

  await context.read<ProjectCubit>().createProject(
  workspaceId: widget.workspace.id,
  name: result['name']!,
  description: result['description'] ?? '',
  ownerId: sessionState.user.id,
  userName: sessionState.user.name,
);
  }

  // =========================
  // Delete Project
  // =========================

  Future<void> _confirmDeleteProject(Project project) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Project'),
          content: Text(
            'Are you sure you want to delete "${project.name}"?\n\n'
            'All tasks, comments and replies inside this project '
            'will also be deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    await context.read<ProjectCubit>().deleteProject(
      projectId: project.id,
    );
  }

  // =========================
  // Build
  // =========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.workspace.name),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateProjectDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Project'),
      ),

      body: BlocConsumer<ProjectCubit, ProjectState>(
        listener: (context, state) {
          if (state is ProjectFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
              ),
            );
          }

          if (state is ProjectCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Project created successfully!'),
              ),
            );
          }
        },

        builder: (context, state) {

          if (state is ProjectsLoading ||
              state is ProjectInitial ||
              state is ProjectOperationLoading ||
              state is ProjectCreated) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is ProjectFailure) {
            return Center(
              child: Text(state.message),
            );
          }

          if (state is ProjectsLoaded) {

            if (state.projects.isEmpty) {
              return const Center(
                child: Text(
                  'No projects yet.\nCreate your first project!',
                  textAlign: TextAlign.center,
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.projects.length,

              separatorBuilder: (_, __) {
                return const SizedBox(height: 12);
              },

              itemBuilder: (context, index) {
                final Project project = state.projects[index];

                // Current authenticated user
                final sessionState = sl<AuthSessionCubit>().state;

                // Check delete permission
                final bool canDelete =
                    sessionState is SessionAuthenticated &&
                    (
                      sessionState.user.id == project.ownerId ||
                      sessionState.user.id == widget.workspace.ownerId
                    );

                return ProjectCard(
                  project: project,

                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TaskView(
                          project: project,
                          workspace: widget.workspace,
                        ),
                      ),
                    );
                  },

                  onDelete: canDelete
                      ? () => _confirmDeleteProject(project)
                      : null,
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
