import 'package:project_management_app/features/dashboard/domain/entities/dashboard_stats.dart';
import 'package:project_management_app/features/dashboard/domain/repositories/dashboard_repository.dart';

class GetDashboardStatsUsecase {
  const GetDashboardStatsUsecase(this.repository);

  final DashboardRepository repository;

  Future<DashboardStats> call({
    required String userId,
  }) {
    return repository.getDashboardStats(
      userId: userId,
    );
  }
}