import '../entities/dashboard_activity.dart';
import '../repositories/dashboard_activity_repository.dart';

class GetRecentActivitiesUsecase {
  final DashboardActivityRepository repository;

  GetRecentActivitiesUsecase(this.repository);

  Future<List<DashboardActivity>> call({
    required List<String> workspaceIds,
  }) async {
    return await repository.getRecentActivities(
      workspaceIds: workspaceIds,
    );
  }
}