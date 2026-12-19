
import 'package:equatable/equatable.dart';

class TaskComment extends Equatable {
  final String id;
  final String taskId;
  final String userId;
  final String userName;
  final String? userPhotoUrl;
  final String message;
  final DateTime? createdAt;

  const TaskComment({
    required this.id,
    required this.taskId,
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
    required this.message,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        taskId,
        userId,
        userName,
        userPhotoUrl,
        message,
        createdAt,
      ];
}
