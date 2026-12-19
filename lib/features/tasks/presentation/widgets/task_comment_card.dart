
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:project_management_app/core/di/injection_container.dart';
import 'package:project_management_app/features/auth/presentation/manager/cubit/auth_session_cubit.dart';
import 'package:project_management_app/features/auth/presentation/manager/cubit/auth_session_state.dart';
import 'package:project_management_app/features/tasks/domain/entities/task_comment.dart';
import 'package:project_management_app/features/tasks/domain/entities/comment_reply.dart';
import 'package:project_management_app/features/tasks/presentation/manager/cubit/comment_cubit.dart';
import 'package:project_management_app/features/tasks/presentation/manager/cubit/comment_state.dart';

class TaskCommentCard extends StatefulWidget {
  const TaskCommentCard({
    super.key,
    required this.comment,
    required this.workspaceId,
    required this.projectId,
    required this.taskId,
  });

  final TaskComment comment;
  final String workspaceId;
  final String projectId;
  final String taskId;

  @override
  State<TaskCommentCard> createState() => _TaskCommentCardState();
}

class _TaskCommentCardState extends State<TaskCommentCard> {
  final TextEditingController _replyController =
      TextEditingController();

  bool _showReplies = false;
  bool _isSending = false;

  void _toggleReplies() {
    setState(() {
      _showReplies = !_showReplies;
    });

    if (_showReplies) {
      context.read<CommentCubit>().watchReplies(
        workspaceId: widget.workspaceId,
        projectId: widget.projectId,
        taskId: widget.taskId,
        commentId: widget.comment.id,
      );
    }
  }

  Future<void> _addReply() async {
    final message = _replyController.text.trim();

    if (message.isEmpty || _isSending) return;

    final sessionState = sl<AuthSessionCubit>().state;

    if (sessionState is! SessionAuthenticated) {
      return;
    }

    setState(() {
      _isSending = true;
    });

    try {
      final reply = CommentReply(
        id: '',
        commentId: widget.comment.id,
        userId: sessionState.user.id,
        userName: sessionState.user.name,
        userPhotoUrl: null,
        message: message,
        createdAt: DateTime.now(),
      );

      await context.read<CommentCubit>().createReply(
        workspaceId: widget.workspaceId,
        projectId: widget.projectId,
        taskId: widget.taskId,
        commentId: widget.comment.id,
        reply: reply,
      );

      if (!mounted) return;

      _replyController.clear();
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.comment.userName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(widget.comment.message),
            const SizedBox(height: 8),
            Text(
              widget.comment.createdAt?.toLocal().toString() ?? '',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const Divider(),

            TextButton.icon(
              onPressed: _toggleReplies,
              icon: Icon(
                _showReplies
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
              ),
              label: Text(
                _showReplies ? 'Hide Replies' : 'View Replies',
              ),
            ),

            if (_showReplies) ...[
              _buildReplies(),
              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _replyController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _addReply(),
                      decoration: const InputDecoration(
                        hintText: 'Write a reply...',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _isSending ? null : _addReply,
                    icon: _isSending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.send),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReplies() {
    return BlocBuilder<CommentCubit, CommentState>(
      builder: (context, state) {
        final replies =
            state.repliesByCommentId[widget.comment.id] ?? [];

        if (replies.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('No replies yet.'),
          );
        }

        return Column(
          children: replies.map((CommentReply reply) {
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
              ),
              leading: const CircleAvatar(
                radius: 16,
                child: Icon(Icons.person, size: 18),
              ),
              title: Text(
                reply.userName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              subtitle: Text(reply.message),
              dense: true,
            );
          }).toList(),
        );
      },
    );
  }
}
