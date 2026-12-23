
import 'package:equatable/equatable.dart';

class DashboardStats extends Equatable {
  final int totalProjects;
  final int totalTasks;
  final int todoTasks;
  final int inProgressTasks;
  final int completedTasks;
  final int overdueTasks;

  const DashboardStats({
    required this.totalProjects,
    required this.totalTasks,
    required this.todoTasks,
    required this.inProgressTasks,
    required this.completedTasks,
    required this.overdueTasks,
  });

  double get completionPercentage {
    if (totalTasks == 0) return 0;

    return completedTasks / totalTasks;
  }

  @override
  List<Object?> get props => [
        totalProjects,
        totalTasks,
        todoTasks,
        inProgressTasks,
        completedTasks,
        overdueTasks,
      ];
}