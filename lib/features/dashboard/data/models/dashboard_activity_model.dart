import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/dashboard_activity.dart';

class DashboardActivityModel extends DashboardActivity {
  const DashboardActivityModel({
    required super.id,
    required super.workspaceId,
    required super.userId,
    required super.userName,
    required super.type,
    required super.targetId,
    required super.targetName,
    required super.createdAt,
  });

  factory DashboardActivityModel.fromJson(
    Map<String, dynamic> json,
    String id,
  ) {
    return DashboardActivityModel(
      id: id,
      workspaceId: json['workspaceId'] as String,
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      type: ActivityType.values.firstWhere(
        (activityType) =>
            activityType.name == json['type'],
      ),
      targetId: json['targetId'] as String,
      targetName: json['targetName'] as String,
      createdAt: (json['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'workspaceId': workspaceId,
      'userId': userId,
      'userName': userName,
      'type': type.name,
      'targetId': targetId,
      'targetName': targetName,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}