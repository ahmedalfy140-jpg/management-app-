
import 'package:project_management_app/features/tasks/domain/entities/task_comment.dart';
import 'package:project_management_app/features/tasks/domain/entities/comment_reply.dart';

abstract class CommentRepository {
  // Comments
  Stream<List<TaskComment>> getComments({
    required String workspaceId,
    required String projectId,
    required String taskId,
  });

  Future<void> addComment({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required TaskComment comment,
  });

  Future<void> deleteComment({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required String commentId,
    required String currentUserId,
  });

  // Replies
  Stream<List<CommentReply>> getReplies({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required String commentId,
  });

  Future<void> addReply({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required String commentId,
    required CommentReply reply,
  });

  Future<void> deleteReply({
    required String workspaceId,
    required String projectId,
    required String taskId,
    required String commentId,
    required String replyId,
    required String currentUserId,
  });
}
