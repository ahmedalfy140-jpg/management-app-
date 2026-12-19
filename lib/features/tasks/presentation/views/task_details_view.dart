
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:project_management_app/core/di/injection_container.dart';
import 'package:project_management_app/features/auth/presentation/manager/cubit/auth_session_cubit.dart';
import 'package:project_management_app/features/auth/presentation/manager/cubit/auth_session_state.dart';
import 'package:project_management_app/features/projects/domain/entities/projects_intities.dart';
import 'package:project_management_app/features/tasks/domain/entities/task.dart';
import 'package:project_management_app/features/tasks/domain/entities/task_comment.dart';
import 'package:project_management_app/features/tasks/presentation/manager/cubit/comment_cubit.dart';
import 'package:project_management_app/features/tasks/presentation/manager/cubit/comment_state.dart';
import 'package:project_management_app/features/tasks/presentation/manager/cubit/task_cubit.dart';
import 'package:project_management_app/features/tasks/presentation/manager/cubit/task_state.dart';
import 'package:project_management_app/features/tasks/presentation/widgets/task_comment_card.dart';
import 'package:project_management_app/features/workspace/domain/entities/workspace_entity.dart';

class TaskDetailsView extends StatelessWidget {
  const TaskDetailsView({
    super.key,
    required this.task,
    required this.project,
    required this.workspace,
  });

  final Task task;
  final Project project;
  final WorkspaceEntity workspace;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<CommentCubit>()
            ..watchComments(
              workspaceId: workspace.id,
              projectId: project.id,
              taskId: task.id,
            ),
        ),
        BlocProvider(
          create: (_) => sl<TaskCubit>(),
        ),
      ],
      child: _TaskDetailsContent(
        task: task,
        project: project,
        workspace: workspace,
      ),
    );
  }
}

class _TaskDetailsContent extends StatefulWidget {
  const _TaskDetailsContent({
    required this.task,
    required this.project,
    required this.workspace,
  });

  final Task task;
  final Project project;
  final WorkspaceEntity workspace;

  @override
  State<_TaskDetailsContent> createState() => _TaskDetailsContentState();
}

class _TaskDetailsContentState extends State<_TaskDetailsContent> {
  final TextEditingController _commentController =
      TextEditingController();

  String? get _currentUserId {
    final sessionState = sl<AuthSessionCubit>().state;

    if (sessionState is SessionAuthenticated) {
      return sessionState.user.id;
    }

    return null;
  }

  bool get _canDeleteTask =>
      _currentUserId != null &&
      _currentUserId == widget.task.createdBy;

  Future<void> _deleteTask() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text(
          'Are you sure you want to delete this task? '
          'All its comments and replies will also be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await context.read<TaskCubit>().deleteTask(
      taskId: widget.task.id,
    );

    if (!mounted) return;

    final state = context.read<TaskCubit>().state;

    if (state is TaskFailure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.message)),
      );
      return;
    }

    Navigator.of(context).pop();
  }

  Future<void> _addComment() async {
    final message = _commentController.text.trim();

    if (message.isEmpty) return;

    final sessionState = sl<AuthSessionCubit>().state;

    if (sessionState is! SessionAuthenticated) return;

    final comment = TaskComment(
      id: '',
      taskId: widget.task.id,
      userId: sessionState.user.id,
      userName: sessionState.user.name,
      userPhotoUrl: null,
      message: message,
      createdAt: DateTime.now(),
    );

    await context.read<CommentCubit>().createComment(
      workspaceId: widget.workspace.id,
      projectId: widget.project.id,
      taskId: widget.task.id,
      comment: comment,
    );

    if (!mounted) return;

    if (context.read<CommentCubit>().state.errorMessage == null) {
      _commentController.clear();
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          if (_canDeleteTask)
            BlocBuilder<TaskCubit, TaskState>(
              builder: (context, state) {
                final isDeleting = state is TaskOperationLoading;

                return IconButton(
                  tooltip: 'Delete Task',
                  onPressed: isDeleting ? null : _deleteTask,
                  icon: isDeleting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.task.title,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.task.description.isEmpty
                        ? 'No description provided.'
                        : widget.task.description,
                  ),
                  const SizedBox(height: 24),
                  const Divider(),
                  _buildInfo('Status', widget.task.status.name),
                  _buildInfo('Priority', widget.task.priority.name),
                  _buildInfo('Project', widget.project.name),
                  _buildInfo('Workspace', widget.workspace.name),
                  _buildInfo('Created By', widget.task.createdBy),
                  _buildInfo(
                    'Assignee',
                    widget.task.assigneeId ?? 'Not assigned',
                  ),
                  _buildInfo(
                    'Due Date',
                    widget.task.dueDate == null
                        ? 'No due date'
                        : widget.task.dueDate!
                            .toLocal()
                            .toString()
                            .split(' ')[0],
                  ),
                  const SizedBox(height: 24),
                  const Divider(),
                  Text(
                    'Comments',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildComments(),
                ],
              ),
            ),
          ),
          _buildCommentInput(),
        ],
      ),
    );
  }

  Widget _buildInfo(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildComments() {
    return BlocConsumer<CommentCubit, CommentState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        }
      },
      builder: (context, state) {
        if (state.isLoading && state.comments.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (state.comments.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(child: Text('No comments yet')),
          );
        }

        return Column(
          children: state.comments.map((comment) {
            return TaskCommentCard(
              comment: comment,
              workspaceId: widget.workspace.id,
              projectId: widget.project.id,
              taskId: widget.task.id,
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildCommentInput() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _commentController,
                minLines: 1,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Write a comment...',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            BlocBuilder<CommentCubit, CommentState>(
              builder: (context, state) {
                return IconButton.filled(
                  onPressed:
                      state.isSubmitting ? null : _addComment,
                  icon: state.isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.send),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
