
import 'package:project_management_app/features/dashboard/data/datasource/dashboard_activity_remote_data_source.dart';

import '../../domain/entities/dashboard_activity.dart';
import '../../domain/repositories/dashboard_activity_repository.dart';


class DashboardActivityRepositoryImpl
    implements DashboardActivityRepository {
  DashboardActivityRepositoryImpl({
    required DashboardActivityRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final DashboardActivityRemoteDataSource _remoteDataSource;

  @override
  Future<List<DashboardActivity>> getRecentActivities({
    required List<String> workspaceIds,
  }) async {
    return _remoteDataSource.getRecentActivities(
      workspaceIds: workspaceIds,
    );
  }

  @override
  Future<void> createActivity({
    required String workspaceId,
    required String userId,
    required String userName,
    required ActivityType type,
    required String targetId,
    required String targetName,
  }) async {
    await _remoteDataSource.createActivity(
      workspaceId: workspaceId,
      userId: userId,
      userName: userName,
      type: type,
      targetId: targetId,
      targetName: targetName,
    );
  }
}
