import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/usecases/get_recent_activities_usecase.dart';
import 'dashboard_activity_state.dart';

class DashboardActivityCubit extends Cubit<DashboardActivityState> {
  DashboardActivityCubit({
    required GetRecentActivitiesUsecase getRecentActivities,
  })  : _getRecentActivities = getRecentActivities,
        super(const DashboardActivityInitial());

  final GetRecentActivitiesUsecase _getRecentActivities;

  Future<void> loadRecentActivities({
    required List<String> workspaceIds,
  }) async {
    emit(const DashboardActivityLoading());

    try {
      final activities = await _getRecentActivities(
        workspaceIds: workspaceIds,
      );

      emit(DashboardActivityLoaded(activities));
    } catch (e) {
      emit(DashboardActivityFailure(e.toString()));
    }
  }
}