import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:project_management_app/features/tasks/domain/entities/task_comment.dart';
import 'package:project_management_app/features/tasks/domain/entities/comment_reply.dart';

// ==================== Comment Model ====================

class CommentModel extends TaskComment {
  const CommentModel({
    required super.id,
    required super.taskId,
    required super.userId,
    required super.userName,
    super.userPhotoUrl,
    required super.message,
    required super.createdAt,
  });

  factory CommentModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data()!;

    return CommentModel(
      id: snapshot.id,
      taskId: data['taskId'] ?? '',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Unknown',
      userPhotoUrl: data['userPhotoUrl'],
      message: data['message'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'taskId': taskId,
      'userId': userId,
      'userName': userName,
      'userPhotoUrl': userPhotoUrl,
      'message': message,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}

// ==================== Comment Reply Model ====================

class CommentReplyModel extends CommentReply {
  const CommentReplyModel({
    required super.id,
    required super.commentId,
    required super.userId,
    required super.userName,
    super.userPhotoUrl,
    required super.message,
    required super.createdAt,
  });

  factory CommentReplyModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data()!;

    return CommentReplyModel(
      id: snapshot.id,
      commentId: data['commentId'] ?? '',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Unknown',
      userPhotoUrl: data['userPhotoUrl'],
      message: data['message'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'commentId': commentId,
      'userId': userId,
      'userName': userName,
      'userPhotoUrl': userPhotoUrl,
      'message': message,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}