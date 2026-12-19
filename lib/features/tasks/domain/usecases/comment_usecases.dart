import 'package:project_management_app/features/tasks/domain/entities/task_comment.dart';
import 'package:project_management_app/features/tasks/domain/entities/comment_reply.dart';
import 'package:project_management_app/features/tasks/domain/repositories/comment_repository.dart';

// Add Comment
class AddComment {
  final CommentRepository repository;

  AddComment(this.repository);

  Future<void> call({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required TaskComment comment,
  }) {
    return repository.addComment(
      workspaceId: workspaceId,
      projectId: projectId,
      taskId: taskId,
      comment: comment,
    );
  }
}

// Get Comments
class GetComments {
  final CommentRepository repository;

  GetComments(this.repository);

  Stream<List<TaskComment>> call({
    required String workspaceId,
    required String projectId,
    required String taskId,
  }) {
    return repository.getComments(
      workspaceId: workspaceId,
      projectId: projectId,
      taskId: taskId,
    );
  }
}

// Add Reply
class AddCommentReply {
  final CommentRepository repository;

  AddCommentReply(this.repository);

  Future<void> call({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required String commentId,
    required CommentReply reply,
  }) {
    return repository.addReply(
      workspaceId: workspaceId,
      projectId: projectId,
      taskId: taskId,
      commentId: commentId,
      reply: reply,
    );
  }
}

// Get Replies
class GetCommentReplies {
  final CommentRepository repository;

  GetCommentReplies(this.repository);

  Stream<List<CommentReply>> call({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required String commentId,
  }) {
    return repository.getReplies(
      workspaceId: workspaceId,
      projectId: projectId,
      taskId: taskId,
      commentId: commentId,
    );
  }
}

// Delete Comment
class DeleteComment {
  final CommentRepository repository;

  DeleteComment(this.repository);

  Future<void> call({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required String commentId,
    required String currentUserId,
  }) {
    return repository.deleteComment(
      workspaceId: workspaceId,
      projectId: projectId,
      taskId: taskId,
      commentId: commentId,
      currentUserId: currentUserId,
    );
  }
}

// Delete Reply
class DeleteCommentReply {
  final CommentRepository repository;

  DeleteCommentReply(this.repository);

  Future<void> call({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required String commentId,
    required String replyId,
    required String currentUserId,
  }) {
    return repository.deleteReply(
      workspaceId: workspaceId,
      projectId: projectId,
      taskId: taskId,
      commentId: commentId,
      replyId: replyId,
      currentUserId: currentUserId,
    );
  }
}