import 'package:equatable/equatable.dart';

import 'package:project_management_app/features/tasks/domain/entities/task_comment.dart';
import 'package:project_management_app/features/tasks/domain/entities/comment_reply.dart';

abstract class CommentState extends Equatable {
  const CommentState();

  @override
  List<Object?> get props => [];
}

class CommentInitial extends CommentState {
  const CommentInitial();
}

class CommentsLoading extends CommentState {
  const CommentsLoading();
}

class CommentsLoaded extends CommentState {
  final List<TaskComment> comments;

  const CommentsLoaded(this.comments);

  @override
  List<Object?> get props => [comments];
}

class RepliesLoaded extends CommentState {
  final String commentId;
  final List<CommentReply> replies;

  const RepliesLoaded({
    required this.commentId,
    required this.replies,
  });

  @override
  List<Object?> get props => [commentId, replies];
}

class CommentOperationLoading extends CommentState {
  const CommentOperationLoading();
}

class CommentOperationSuccess extends CommentState {
  final String message;

  const CommentOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class CommentError extends CommentState {
  final String message;

  const CommentError(this.message);

  @override
  List<Object?> get props => [message];
} 