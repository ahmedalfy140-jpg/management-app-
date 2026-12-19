
import 'package:equatable/equatable.dart';

class CommentReply extends Equatable {
  final String id;
  final String commentId;
  final String userId;
  final String userName;
  final String? userPhotoUrl;
  final String message;
  final DateTime? createdAt;

  const CommentReply({
    required this.id,
    required this.commentId,
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
    required this.message,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        commentId,
        userId,
        userName,
        userPhotoUrl,
        message,
        createdAt,
      ];
}

