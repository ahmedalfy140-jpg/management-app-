
import '../entities/dashboard_activity.dart';
import '../repositories/dashboard_activity_repository.dart';

class CreateDashboardActivityUsecase {
  CreateDashboardActivityUsecase(this.repository);

  final DashboardActivityRepository repository;

  Future<void> call({
    required String workspaceId,
    required String userId,
    required String userName,
    required ActivityType type,
    required String targetId,
    required String targetName,
  }) async {
    await repository.createActivity(
      workspaceId: workspaceId,
      userId: userId,
      userName: userName,
      type: type,
      targetId: targetId,
      targetName: targetName,
    );
  }
}
