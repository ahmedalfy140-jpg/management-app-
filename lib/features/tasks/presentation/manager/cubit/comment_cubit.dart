import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:project_management_app/features/tasks/domain/entities/task_comment.dart';
import 'package:project_management_app/features/tasks/domain/entities/comment_reply.dart';

import 'package:project_management_app/features/tasks/domain/usecases/comment_usecases.dart';

import 'comment_state.dart';

class CommentCubit extends Cubit<CommentState> {
  final AddComment addComment;
  final GetComments getComments;
  final DeleteComment deleteComment;

  final AddCommentReply addCommentReply;
  final GetCommentReplies getCommentReplies;
  final DeleteCommentReply deleteCommentReply;

  CommentCubit({
    required this.addComment,
    required this.getComments,
    required this.deleteComment,
    required this.addCommentReply,
    required this.getCommentReplies,
    required this.deleteCommentReply,
  }) : super(const CommentInitial());

  StreamSubscription<List<TaskComment>>? _commentsSubscription;
  StreamSubscription<List<CommentReply>>? _repliesSubscription;

  // ==================== Get Comments ====================

  void watchComments({
    required String workspaceId,
    required String projectId,
    required String taskId,
  }) {
    emit(const CommentsLoading());

    _commentsSubscription?.cancel();

    _commentsSubscription = getComments(
      workspaceId: workspaceId,
      projectId: projectId,
      taskId: taskId,
    ).listen(
      (comments) {
        if (!isClosed) {
          emit(CommentsLoaded(comments));
        }
      },
      onError: (error) {
        if (!isClosed) {
          emit(CommentError(error.toString()));
        }
      },
    );
  }

  // ==================== Add Comment ====================

  Future<void> createComment({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required TaskComment comment,
  }) async {
    emit(const CommentOperationLoading());

    try {
      await addComment(
        workspaceId: workspaceId,
        projectId: projectId,
        taskId: taskId,
        comment: comment,
      );

      if (!isClosed) {
        emit(const CommentOperationSuccess('Comment added successfully'));
      }
    } catch (e) {
      if (!isClosed) {
        emit(CommentError(e.toString()));
      }
    }
  }

  // ==================== Delete Comment ====================

  Future<void> removeComment({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required String commentId,
    required String currentUserId,
  }) async {
    emit(const CommentOperationLoading());

    try {
      await deleteComment(
        workspaceId: workspaceId,
        projectId: projectId,
        taskId: taskId,
        commentId: commentId,
        currentUserId: currentUserId,
      );

      if (!isClosed) {
        emit(const CommentOperationSuccess('Comment deleted successfully'));
      }
    } catch (e) {
      if (!isClosed) {
        emit(CommentError(e.toString()));
      }
    }
  }

  // ==================== Get Replies ====================

  void watchReplies({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required String commentId,
  }) {
    _repliesSubscription?.cancel();

    _repliesSubscription = getCommentReplies(
      workspaceId: workspaceId,
      projectId: projectId,
      taskId: taskId,
      commentId: commentId,
    ).listen(
      (replies) {
        if (!isClosed) {
          emit(
            RepliesLoaded(
              commentId: commentId,
              replies: replies,
            ),
          );
        }
      },
      onError: (error) {
        if (!isClosed) {
          emit(CommentError(error.toString()));
        }
      },
    );
  }

  // ==================== Add Reply ====================

  Future<void> createReply({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required String commentId,
    required CommentReply reply,
  }) async {
    emit(const CommentOperationLoading());

    try {
      await addCommentReply(
        workspaceId: workspaceId,
        projectId: projectId,
        taskId: taskId,
        commentId: commentId,
        reply: reply,
      );

      if (!isClosed) {
        emit(const CommentOperationSuccess('Reply added successfully'));
      }
    } catch (e) {
      if (!isClosed) {
        emit(CommentError(e.toString()));
      }
    }
  }

  // ==================== Delete Reply ====================

  Future<void> removeReply({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required String commentId,
    required String replyId,
    required String currentUserId,
  }) async {
    emit(const CommentOperationLoading());

    try {
      await deleteCommentReply(
        workspaceId: workspaceId,
        projectId: projectId,
        taskId: taskId,
        commentId: commentId,
        replyId: replyId,
        currentUserId: currentUserId,
      );

      if (!isClosed) {
        emit(const CommentOperationSuccess('Reply deleted successfully'));
      }
    } catch (e) {
      if (!isClosed) {
        emit(CommentError(e.toString()));
      }
    }
  }

  @override
  Future<void> close() async {
    await _commentsSubscription?.cancel();
    await _repliesSubscription?.cancel();
    return super.close();
  }
}