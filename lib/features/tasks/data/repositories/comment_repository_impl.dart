
import 'package:project_management_app/features/tasks/data/data/comment_remote_data_source.dart';
import 'package:project_management_app/features/tasks/data/models/comment_models.dart';

import 'package:project_management_app/features/tasks/domain/entities/task_comment.dart';
import 'package:project_management_app/features/tasks/domain/entities/comment_reply.dart';
import 'package:project_management_app/features/tasks/domain/repositories/comment_repository.dart';

class CommentRepositoryImpl implements CommentRepository {
  final CommentRemoteDataSource remoteDataSource;

  CommentRepositoryImpl({
    required this.remoteDataSource,
  });

  // ==================== Comments ====================

  @override
  Stream<List<TaskComment>> getComments({
    required String workspaceId,
    required String projectId,
    required String taskId,
  }) {
    return remoteDataSource.getComments(
      taskId: taskId,
    );
  }

  @override
  Future<void> addComment({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required TaskComment comment,
  }) {
    return remoteDataSource.addComment(
      taskId: taskId,
      comment: CommentModel(
        id: comment.id,
        taskId: comment.taskId,
        userId: comment.userId,
        userName: comment.userName,
        userPhotoUrl: comment.userPhotoUrl,
        message: comment.message,
        createdAt: comment.createdAt,
      ),
    );
  }

  @override
  Future<void> deleteComment({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required String commentId,
    required String currentUserId,
  }) {
    return remoteDataSource.deleteComment(
      taskId: taskId,
      commentId: commentId,
    );
  }

  // ==================== Replies ====================

  @override
  Stream<List<CommentReply>> getReplies({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required String commentId,
  }) {
    return remoteDataSource.getReplies(
      taskId: taskId,
      commentId: commentId,
    );
  }

  @override
  Future<void> addReply({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required String commentId,
    required CommentReply reply,
  }) {
    return remoteDataSource.addReply(
      taskId: taskId,
      commentId: commentId,
      reply: CommentReplyModel(
        id: reply.id,
        commentId: reply.commentId,
        userId: reply.userId,
        userName: reply.userName,
        userPhotoUrl: reply.userPhotoUrl,
        message: reply.message,
        createdAt: reply.createdAt,
      ),
    );
  }

  @override
  Future<void> deleteReply({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required String commentId,
    required String replyId,
    required String currentUserId,
  }) {
    return remoteDataSource.deleteReply(
      taskId: taskId,
      commentId: commentId,
      replyId: replyId,
    );
  }
}