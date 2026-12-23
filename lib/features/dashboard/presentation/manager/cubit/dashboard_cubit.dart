
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:project_management_app/features/dashboard/domain/usecases/get_dashboard_stats_usecase.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({
    required GetDashboardStatsUsecase getDashboardStats,
  }) : _getDashboardStats = getDashboardStats,
       super(const DashboardInitial());

  final GetDashboardStatsUsecase _getDashboardStats;

  Future<void> loadDashboard({required String userId}) async {
    emit(const DashboardLoading());

    try {
      final stats = await _getDashboardStats(userId: userId);
      emit(DashboardLoaded(stats));
    } catch (error) {
      emit(DashboardFailure(error.toString()));
    }
  }
}