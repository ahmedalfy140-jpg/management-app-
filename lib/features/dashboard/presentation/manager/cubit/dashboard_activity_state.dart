import 'package:equatable/equatable.dart';

import '../../../domain/entities/dashboard_activity.dart';

abstract class DashboardActivityState extends Equatable {
  const DashboardActivityState();

  @override
  List<Object?> get props => [];
}

class DashboardActivityInitial extends DashboardActivityState {
  const DashboardActivityInitial();
}

class DashboardActivityLoading extends DashboardActivityState {
  const DashboardActivityLoading();
}

class DashboardActivityLoaded extends DashboardActivityState {
  final List<DashboardActivity> activities;

  const DashboardActivityLoaded(this.activities);

  @override
  List<Object?> get props => [activities];
}

class DashboardActivityFailure extends DashboardActivityState {
  final String message;

  const DashboardActivityFailure(this.message);

  @override
  List<Object?> get props => [message];
}