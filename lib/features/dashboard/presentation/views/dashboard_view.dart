
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../auth/domain/usecase/logout_user.dart';
import '../../../auth/presentation/manager/cubit/auth_session_cubit.dart';
import '../../../auth/presentation/manager/cubit/auth_session_state.dart';
import '../../../workspace/presentation/manager/cubit/workspace_cubit.dart';
import '../../../workspace/presentation/manager/cubit/workspace_state.dart';
import '../../../workspace/presentation/widgets/create_workspace_dialog.dart';
import '../../../workspace/presentation/views/workspaces_view.dart';
import '../../../team/presentation/views/my_invitations_view.dart';
import '../../domain/entities/dashboard_activity.dart';
import '../manager/cubit/dashboard_cubit.dart';
import '../manager/cubit/dashboard_state.dart';
import '../manager/cubit/dashboard_activity_cubit.dart';
import '../manager/cubit/dashboard_activity_state.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final sessionState = sl<AuthSessionCubit>().state;

    if (sessionState is! SessionAuthenticated) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final user = sessionState.user;

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<DashboardCubit>()
            ..loadDashboard(userId: user.id),
        ),
        BlocProvider(
          create: (_) => sl<DashboardActivityCubit>(),
        ),
        BlocProvider(
          create: (_) => sl<WorkspaceCubit>(),
        ),
      ],
      child: _DashboardContent(
        userName: user.name,
        userId: user.id,
      ),
    );
  }
}

class _DashboardContent extends StatefulWidget {
  const _DashboardContent({
    required this.userName,
    required this.userId,
  });

  final String userName;
  final String userId;

  @override
  State<_DashboardContent> createState() =>
      _DashboardContentState();
}

class _DashboardContentState extends State<_DashboardContent> {
  Future<void> _showCreateWorkspaceDialog() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const CreateWorkspaceDialog(),
    );

    if (!mounted || name == null) return;

    await context.read<WorkspaceCubit>().create(
          name: name,
          ownerId: widget.userId,
        );
  }

  void _refreshDashboard() {
    context.read<DashboardCubit>().loadDashboard(
          userId: widget.userId,
        );

    context.read<WorkspaceCubit>().watchWorkspaces(
          widget.userId,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<WorkspaceCubit, WorkspaceState>(
      listener: (context, state) {
        if (state is WorkspacesLoaded) {
          final workspaceIds = state.workspaces
              .map((workspace) => workspace.id)
              .toList();

          if (workspaceIds.isNotEmpty) {
            context
                .read<DashboardActivityCubit>()
                .loadRecentActivities(
                  workspaceIds: workspaceIds,
                );
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Task Manager'),
          actions: [
            IconButton(
              tooltip: 'Refresh Dashboard',
              onPressed: _refreshDashboard,
              icon: const Icon(Icons.refresh),
            ),
            IconButton(
              tooltip: 'My Invitations',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MyInvitationsView(),
                  ),
                );
              },
              icon: const Icon(Icons.mail_outline),
            ),
            IconButton(
              tooltip: 'Logout',
              onPressed: () async {
                await sl<LogoutUser>()();
              },
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'dashboard_create_workspace',
          onPressed: _showCreateWorkspaceDialog,
          icon: const Icon(Icons.add),
          label: const Text('New Workspace'),
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Text(
                  'Welcome, ${widget.userName}!',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              _DashboardStatistics(userId: widget.userId),
              const Divider(height: 24),
               const WorkspacesView(embedded: true),

              

              const Divider(height: 24),
             
              const _RecentActivitiesSection(),
            ],
          ),
        ),
      ),
    );
  }
}

// Dashboard Statistics

class _DashboardStatistics extends StatelessWidget {
  const _DashboardStatistics({
    required this.userId,
  });

  final String userId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        if (state is DashboardLoading ||
            state is DashboardInitial) {
          return const SizedBox(
            height: 180,
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (state is DashboardFailure) {
          return SizedBox(
            height: 150,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Failed to load dashboard statistics',
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () {
                      context
                          .read<DashboardCubit>()
                          .loadDashboard(userId: userId);
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try Again'),
                  ),
                ],
              ),
            ),
          );
        }

        if (state is DashboardLoaded) {
          final stats = state.stats;

          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Overview',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.2,
                  children: [
                    _StatCard(
                      title: 'Projects',
                      value: stats.totalProjects,
                      icon: Icons.folder_outlined,
                      color: Colors.blue,
                    ),
                    _StatCard(
                      title: 'Total Tasks',
                      value: stats.totalTasks,
                      icon: Icons.task_alt,
                      color: Colors.purple,
                    ),
                    _StatCard(
                      title: 'To Do',
                      value: stats.todoTasks,
                      icon: Icons.pending_actions,
                      color: Colors.orange,
                    ),
                    _StatCard(
                      title: 'In Progress',
                      value: stats.inProgressTasks,
                      icon: Icons.autorenew,
                      color: Colors.blue,
                    ),
                    _StatCard(
                      title: 'Completed',
                      value: stats.completedTasks,
                      icon: Icons.check_circle_outline,
                      color: Colors.green,
                    ),
                    _StatCard(
                      title: 'Overdue',
                      value: stats.overdueTasks,
                      icon: Icons.warning_amber_rounded,
                      color: Colors.red,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Completion Rate',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${(stats.completionPercentage * 100).toStringAsFixed(1)}%',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: stats.completionPercentage,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                ),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

// Recent Activities

class _RecentActivitiesSection extends StatelessWidget {
  const _RecentActivitiesSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkspaceCubit, WorkspaceState>(
      builder: (context, workspaceState) {
        if (workspaceState is WorkspacesLoaded &&
            workspaceState.workspaces.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: Text(
                'Create or join a workspace to see recent activities.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return BlocBuilder<DashboardActivityCubit,
            DashboardActivityState>(
          builder: (context, state) {
            if (state is DashboardActivityInitial ||
                state is DashboardActivityLoading) {
              return const Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (state is DashboardActivityFailure) {
              return Padding(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: Column(
                    children: [
                      const Text(
                        'Failed to load recent activities',
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () {
                          final workspaceState =
                              context.read<WorkspaceCubit>().state;

                          if (workspaceState is WorkspacesLoaded) {
                            context
                                .read<DashboardActivityCubit>()
                                .loadRecentActivities(
                                  workspaceIds: workspaceState.workspaces
                                      .map((workspace) => workspace.id)
                                      .toList(),
                                );
                          }
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try Again'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (state is DashboardActivityLoaded) {
              if (state.activities.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'No recent activities yet.',
                    ),
                  ),
                );
              }

              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recent Activities',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.activities.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final activity = state.activities[index];

                        return _ActivityTile(
                          activity: activity,
                        );
                      },
                    ),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        );
      },
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    required this.activity,
  });

  final DashboardActivity activity;

  IconData get _activityIcon {
    switch (activity.type) {
      case ActivityType.projectCreated:
        return Icons.create_new_folder_outlined;
      case ActivityType.taskCreated:
        return Icons.add_task;
      case ActivityType.taskStatusChanged:
        return Icons.sync_alt;
      case ActivityType.commentAdded:
        return Icons.comment_outlined;
      case ActivityType.replyAdded:
        return Icons.reply;
    }
  }

  String get _activityAction {
    switch (activity.type) {
      case ActivityType.projectCreated:
        return 'created a project';
      case ActivityType.taskCreated:
        return 'created a task';
      case ActivityType.taskStatusChanged:
        return 'changed task status';
      case ActivityType.commentAdded:
        return 'added a comment';
      case ActivityType.replyAdded:
        return 'replied to a comment';
    }
  }

  String _formatDate(DateTime date) {
    final difference = DateTime.now().difference(date.toLocal());

    if (difference.isNegative || difference.inSeconds < 60) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 4,
      ),
      leading: CircleAvatar(
        backgroundColor:
            Theme.of(context).colorScheme.primaryContainer,
        child: Icon(
          _activityIcon,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      title: Text(
        '${activity.userName} $_activityAction',
        style: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        activity.targetName,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        _formatDate(activity.createdAt),
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}

// Statistics Card

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 8,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: color,
              size: 26,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$value',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
