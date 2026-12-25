
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:project_management_app/features/tasks/domain/entities/task_comment.dart';
import 'package:project_management_app/features/tasks/domain/entities/comment_reply.dart';
import 'package:project_management_app/features/tasks/domain/usecases/comment_usecases.dart';

import 'package:project_management_app/features/dashboard/domain/entities/dashboard_activity.dart';
import 'package:project_management_app/features/dashboard/domain/usecases/create_dashboard_activity_usecase.dart';

import 'comment_state.dart';

class CommentCubit extends Cubit<CommentState> {
  CommentCubit({
    required this.addComment,
    required this.getComments,
    required this.deleteComment,
    required this.addCommentReply,
    required this.getCommentReplies,
    required this.deleteCommentReply,
    required this.createDashboardActivity,
  }) : super(const CommentState());

  final AddComment addComment;
  final GetComments getComments;
  final DeleteComment deleteComment;
  final AddCommentReply addCommentReply;
  final GetCommentReplies getCommentReplies;
  final DeleteCommentReply deleteCommentReply;

  final CreateDashboardActivityUsecase createDashboardActivity;

  StreamSubscription<List<TaskComment>>? _commentsSubscription;

  final Map<String, StreamSubscription<List<CommentReply>>>
      _repliesSubscriptions = {};

  void watchComments({
    required String workspaceId,
    required String projectId,
    required String taskId,
  }) {
    emit(state.copyWith(
      isLoading: true,
      clearError: true,
    ));

    _commentsSubscription?.cancel();

    _commentsSubscription = getComments(
      workspaceId: workspaceId,
      projectId: projectId,
      taskId: taskId,
    ).listen(
      (comments) {
        if (isClosed) return;

        emit(state.copyWith(
          comments: comments,
          isLoading: false,
          clearError: true,
        ));
      },
      onError: (error) {
        if (isClosed) return;

        emit(state.copyWith(
          isLoading: false,
          errorMessage: error.toString(),
        ));
      },
    );
  }

  void watchReplies({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required String commentId,
  }) {
    _repliesSubscriptions[commentId]?.cancel();

    _repliesSubscriptions[commentId] = getCommentReplies(
      workspaceId: workspaceId,
      projectId: projectId,
      taskId: taskId,
      commentId: commentId,
    ).listen(
      (replies) {
        if (isClosed) return;

        final updatedReplies = Map<String, List<CommentReply>>.from(
          state.repliesByCommentId,
        );

        updatedReplies[commentId] = replies;

        emit(state.copyWith(
          repliesByCommentId: updatedReplies,
          clearError: true,
        ));
      },
      onError: (error) {
        if (isClosed) return;

        emit(state.copyWith(
          errorMessage: error.toString(),
        ));
      },
    );
  }

  Future<void> createComment({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required TaskComment comment,
    required String userId,
    required String userName,
    required String taskName,
  }) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
    ));

    try {
      await addComment(
        workspaceId: workspaceId,
        projectId: projectId,
        taskId: taskId,
        comment: comment,
      );

      if (isClosed) return;

      await createDashboardActivity(
        workspaceId: workspaceId,
        userId: userId,
        userName: userName,
        type: ActivityType.commentAdded,
        targetId: taskId,
        targetName: taskName,
      );

      if (isClosed) return;

      emit(state.copyWith(
        isSubmitting: false,
        successMessage: 'Comment added successfully',
      ));
    } catch (error) {
      if (isClosed) return;

      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: error.toString(),
      ));
    }
  }


Future<void> createReply({
  required String workspaceId,
  required String projectId,
  required String taskId,
  required String commentId,
  required CommentReply reply,
  required String userId,
  required String userName,
  required String taskName,
}) async {
  emit(state.copyWith(
    isSubmitting: true,
    clearError: true,
    clearSuccess: true,
  ));

  try {
    // Add reply
    await addCommentReply(
      workspaceId: workspaceId,
      projectId: projectId,
      taskId: taskId,
      commentId: commentId,
      reply: reply,
    );

    if (isClosed) return;

    // Create activity
    await createDashboardActivity(
      workspaceId: workspaceId,
      userId: userId,
      userName: userName,
      type: ActivityType.replyAdded,
      targetId: taskId,
      targetName: taskName,
    );

    if (isClosed) return;

    emit(state.copyWith(
      isSubmitting: false,
      successMessage: 'Reply added successfully',
    ));
  } catch (error) {
    if (isClosed) return;

    emit(state.copyWith(
      isSubmitting: false,
      errorMessage: error.toString(),
    ));
  }
}


  Future<void> removeComment({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required String commentId,
    required String currentUserId,
  }) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
    ));

    try {
      await deleteComment(
        workspaceId: workspaceId,
        projectId: projectId,
        taskId: taskId,
        commentId: commentId,
        currentUserId: currentUserId,
      );

      if (isClosed) return;

      final updatedReplies = Map<String, List<CommentReply>>.from(
        state.repliesByCommentId,
      )..remove(commentId);

      await _repliesSubscriptions.remove(commentId)?.cancel();

      emit(state.copyWith(
        repliesByCommentId: updatedReplies,
        isSubmitting: false,
        successMessage: 'Comment deleted successfully',
      ));
    } catch (error) {
      if (isClosed) return;

      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: error.toString(),
      ));
    }
  }

  Future<void> removeReply({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required String commentId,
    required String replyId,
    required String currentUserId,
  }) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
    ));

    try {
      await deleteCommentReply(
        workspaceId: workspaceId,
        projectId: projectId,
        taskId: taskId,
        commentId: commentId,
        replyId: replyId,
        currentUserId: currentUserId,
      );

      if (isClosed) return;

      emit(state.copyWith(
        isSubmitting: false,
        successMessage: 'Reply deleted successfully',
      ));
    } catch (error) {
      if (isClosed) return;

      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: error.toString(),
      ));
    }
  }

  @override
  Future<void> close() async {
    await _commentsSubscription?.cancel();

    for (final subscription in _repliesSubscriptions.values) {
      await subscription.cancel();
    }

    _repliesSubscriptions.clear();

    return super.close();
  }
}
