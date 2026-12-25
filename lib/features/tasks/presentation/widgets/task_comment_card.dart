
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
    required this.taskName,
  });

  final TaskComment comment;
  final String workspaceId;
  final String projectId;
  final String taskId;
  final String taskName;

  @override
  State<TaskCommentCard> createState() => _TaskCommentCardState();
}

class _TaskCommentCardState extends State<TaskCommentCard> {
  final TextEditingController _replyController =
      TextEditingController();

  bool _showReplies = false;
  bool _isSending = false;
  bool _isDeleting = false;

  String? get _currentUserId {
    final sessionState = sl<AuthSessionCubit>().state;

    if (sessionState is SessionAuthenticated) {
      return sessionState.user.id;
    }

    return null;
  }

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

    if (sessionState is! SessionAuthenticated) return;

    setState(() => _isSending = true);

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
        userId: sessionState.user.id,
        userName: sessionState.user.name,
        taskName: widget.taskName,
      );

      if (!mounted) return;

      _replyController.clear();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add reply: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  Future<bool> _confirmDelete(String title) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: const Text(
            'Are you sure you want to delete this item?',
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
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  Future<void> _deleteComment() async {
    if (_isDeleting) return;

    final confirmed = await _confirmDelete('Delete Comment');

    if (!confirmed || !mounted) return;

    final userId = _currentUserId;

    if (userId == null) return;

    setState(() => _isDeleting = true);

    try {
      await context.read<CommentCubit>().removeComment(
        workspaceId: widget.workspaceId,
        projectId: widget.projectId,
        taskId: widget.taskId,
        commentId: widget.comment.id,
        currentUserId: userId,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete comment: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  Future<void> _deleteReply(CommentReply reply) async {
    final confirmed = await _confirmDelete('Delete Reply');

    if (!confirmed || !mounted) return;

    final userId = _currentUserId;

    if (userId == null) return;

    try {
      await context.read<CommentCubit>().removeReply(
        workspaceId: widget.workspaceId,
        projectId: widget.projectId,
        taskId: widget.taskId,
        commentId: widget.comment.id,
        replyId: reply.id,
        currentUserId: userId,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete reply: $e')),
      );
    }
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = _currentUserId;

    final canDeleteComment =
        currentUserId != null &&
        currentUserId == widget.comment.userId;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.comment.userName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (canDeleteComment)
                  IconButton(
                    onPressed:
                        _isDeleting ? null : _deleteComment,
                    icon: _isDeleting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                  ),
              ],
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
            final canDeleteReply =
                _currentUserId == reply.userId ||
                _currentUserId == widget.comment.userId;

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
              trailing: canDeleteReply
                  ? IconButton(
                      onPressed: () => _deleteReply(reply),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: 20,
                      ),
                    )
                  : null,
            );
          }).toList(),
        );
      },
    );
  }
}
