
import 'package:equatable/equatable.dart';

enum ActivityType {
  projectCreated,
  taskCreated,
  taskStatusChanged,
  commentAdded,
  replyAdded,
}

class DashboardActivity extends Equatable {
  final String id;
  final String workspaceId;
  final String userId;
  final String userName;
  final ActivityType type;
  final String targetId;
  final String targetName;
  final DateTime createdAt;

  const DashboardActivity({
    required this.id,
    required this.workspaceId,
    required this.userId,
    required this.userName,
    required this.type,
    required this.targetId,
    required this.targetName,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        workspaceId,
        userId,
        userName,
        type,
        targetId,
        targetName,
        createdAt,
      ];
}
