
import '../entities/dashboard_activity.dart';

abstract class DashboardActivityRepository {
  Future<List<DashboardActivity>> getRecentActivities({
    required List<String> workspaceIds,
  });

  Future<void> createActivity({
    required String workspaceId,
    required String userId,
    required String userName,
    required ActivityType type,
    required String targetId,
    required String targetName,
  });
}
