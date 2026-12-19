import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:project_management_app/features/tasks/data/models/comment_models.dart';

class CommentRemoteDataSource {
  CommentRemoteDataSource({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;

  // ==================== Comments Collection ====================

  CollectionReference<Map<String, dynamic>> _comments(String taskId) {
    return _firestore
        .collection('tasks')
        .doc(taskId)
        .collection('comments');
  }

  // ==================== Get Comments ====================

  Stream<List<CommentModel>> getComments({
    required String taskId,
  }) {
    return _comments(taskId)
        .orderBy('createdAt')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return CommentModel.fromFirestore(doc);
      }).toList();
    });
  }

  // ==================== Add Comment ====================

  Future<void> addComment({
    required String taskId,
    required CommentModel comment,
  }) async {
    await _comments(taskId).add(comment.toFirestore());
  }

  // ==================== Delete Comment ====================

  Future<void> deleteComment({
    required String taskId,
    required String commentId,
  }) async {
    final commentRef = _comments(taskId).doc(commentId);

    // Get all replies belonging to this comment.
    final repliesSnapshot =
        await commentRef.collection('replies').get();

    // Delete replies in batches to respect Firestore's
    // maximum of 500 write operations per batch.
    for (var i = 0; i < repliesSnapshot.docs.length; i += 499) {
      final batch = _firestore.batch();

      final end = (i + 499 < repliesSnapshot.docs.length)
          ? i + 499
          : repliesSnapshot.docs.length;

      for (final reply in repliesSnapshot.docs.sublist(i, end)) {
        batch.delete(reply.reference);
      }

      await batch.commit();
    }

    // Delete the comment after deleting its replies.
    await commentRef.delete();
  }

  // ==================== Replies Collection ====================

  CollectionReference<Map<String, dynamic>> _replies({
    required String taskId,
    required String commentId,
  }) {
    return _comments(taskId)
        .doc(commentId)
        .collection('replies');
  }

  // ==================== Get Replies ====================

  Stream<List<CommentReplyModel>> getReplies({
    required String taskId,
    required String commentId,
  }) {
    return _replies(
      taskId: taskId,
      commentId: commentId,
    ).orderBy('createdAt').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return CommentReplyModel.fromFirestore(doc);
      }).toList();
    });
  }

  // ==================== Add Reply ====================

  Future<void> addReply({
    required String taskId,
    required String commentId,
    required CommentReplyModel reply,
  }) async {
    await _replies(
      taskId: taskId,
      commentId: commentId,
    ).add(reply.toFirestore());
  }

  // ==================== Delete Reply ====================

  Future<void> deleteReply({
    required String taskId,
    required String commentId,
    required String replyId,
  }) async {
    await _replies(
      taskId: taskId,
      commentId: commentId,
    ).doc(replyId).delete();
  }
}