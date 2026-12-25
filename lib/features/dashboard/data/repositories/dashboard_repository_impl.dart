
import 'package:project_management_app/features/dashboard/data/datasource/dashboard_remote_data_source.dart';
import 'package:project_management_app/features/dashboard/domain/entities/dashboard_stats.dart';
import 'package:project_management_app/features/dashboard/domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl({
    required DashboardRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final DashboardRemoteDataSource _remoteDataSource;

  @override
  Future<DashboardStats> getDashboardStats({
    required String userId,
  }) {
    return _remoteDataSource.getDashboardStats(
      userId: userId,
    );
  }
}