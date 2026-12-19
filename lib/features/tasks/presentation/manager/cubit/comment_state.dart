
import 'package:equatable/equatable.dart';

import 'package:project_management_app/features/tasks/domain/entities/task_comment.dart';
import 'package:project_management_app/features/tasks/domain/entities/comment_reply.dart';

class CommentState extends Equatable {
  final List<TaskComment> comments;
  final Map<String, List<CommentReply>> repliesByCommentId;
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;
  final String? successMessage;

  const CommentState({
    this.comments = const [],
    this.repliesByCommentId = const {},
    this.isLoading = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.successMessage,
  });

  CommentState copyWith({
    List<TaskComment>? comments,
    Map<String, List<CommentReply>>? repliesByCommentId,
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return CommentState(
      comments: comments ?? this.comments,
      repliesByCommentId:
          repliesByCommentId ?? this.repliesByCommentId,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage:
          clearError ? null : errorMessage ?? this.errorMessage,
      successMessage:
          clearSuccess ? null : successMessage ?? this.successMessage,
    );
  }

  @override
  List<Object?> get props => [
        comments,
        repliesByCommentId,
        isLoading,
        isSubmitting,
        errorMessage,
        successMessage,
      ];
}
