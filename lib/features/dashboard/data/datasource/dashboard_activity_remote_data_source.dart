
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/dashboard_activity.dart';
import '../models/dashboard_activity_model.dart';

class DashboardActivityRemoteDataSource {
  DashboardActivityRemoteDataSource({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _activities =>
      _firestore.collection('activities');

  // Get recent activities
  Future<List<DashboardActivityModel>> getRecentActivities({
    required List<String> workspaceIds,
  }) async {
    if (workspaceIds.isEmpty) return [];

    final query = await _activities
        .where(
          'workspaceId',
          whereIn: workspaceIds.take(10).toList(),
        )
        .orderBy('createdAt', descending: true)
        .limit(20)
        .get();

    return query.docs.map((doc) {
      return DashboardActivityModel.fromJson(
        doc.data(),
        doc.id,
      );
    }).toList();
  }

  // Create activity
  Future<void> createActivity({
    required String workspaceId,
    required String userId,
    required String userName,
    required ActivityType type,
    required String targetId,
    required String targetName,
  }) async {
    await _activities.add({
      'workspaceId': workspaceId,
      'userId': userId,
      'userName': userName,
      'type': type.name,
      'targetId': targetId,
      'targetName': targetName,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
