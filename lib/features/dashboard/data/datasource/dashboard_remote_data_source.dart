
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:project_management_app/features/tasks/domain/entities/task.dart';
import 'package:project_management_app/features/dashboard/domain/entities/dashboard_stats.dart';

class DashboardRemoteDataSource {
  DashboardRemoteDataSource({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;

  Future<DashboardStats> getDashboardStats({
    required String userId,
  }) async {
    // 1. Get all workspaces where the user is a member.
    final workspacesSnapshot = await _firestore
        .collection('workspaces')
        .where('memberIds', arrayContains: userId)
        .get();

    if (workspacesSnapshot.docs.isEmpty) {
      return const DashboardStats(
        totalProjects: 0,
        totalTasks: 0,
        todoTasks: 0,
        inProgressTasks: 0,
        completedTasks: 0,
        overdueTasks: 0,
      );
    }

    final workspaceIds = workspacesSnapshot.docs
        .map((document) => document.id)
        .toList();

    int totalProjects = 0;
    int totalTasks = 0;
    int todoTasks = 0;
    int inProgressTasks = 0;
    int completedTasks = 0;
    int overdueTasks = 0;

    final now = DateTime.now();

    // 2. Get projects and tasks for each workspace.
    for (final workspaceId in workspaceIds) {
      final projectsSnapshot = await _firestore
          .collection('projects')
          .where('workspaceId', isEqualTo: workspaceId)
          .get();

      totalProjects += projectsSnapshot.docs.length;

      final tasksSnapshot = await _firestore
          .collection('tasks')
          .where('workspaceId', isEqualTo: workspaceId)
          .get();

      for (final taskDoc in tasksSnapshot.docs) {
        final task = taskDoc.data();

        totalTasks++;

        final status = task['status'];

        if (status == TaskStatus.todo.name) {
          todoTasks++;
        } else if (status == TaskStatus.inprogress.name) {
          inProgressTasks++;
        } else if (status == TaskStatus.done.name) {
          completedTasks++;
        }

        final dueDate = task['dueDate'];

        if (dueDate is Timestamp &&
            dueDate.toDate().isBefore(now) &&
            status != TaskStatus.done.name) {
          overdueTasks++;
        }
      }
    }

    return DashboardStats(
      totalProjects: totalProjects,
      totalTasks: totalTasks,
      todoTasks: todoTasks,
      inProgressTasks: inProgressTasks,
      completedTasks: completedTasks,
      overdueTasks: overdueTasks,
    );
  }
}
  