
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../auth/domain/usecase/logout_user.dart';
import '../../../auth/presentation/manager/cubit/auth_session_cubit.dart';
import '../../../auth/presentation/manager/cubit/auth_session_state.dart';
import '../../../workspace/presentation/manager/cubit/workspace_cubit.dart';
import '../../../workspace/presentation/widgets/create_workspace_dialog.dart';
import '../../../workspace/presentation/views/workspaces_view.dart';
import '../../../team/presentation/views/my_invitations_view.dart';
import '../manager/cubit/dashboard_cubit.dart';
import '../manager/cubit/dashboard_state.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Manager'),
        actions: [
          IconButton(
            tooltip: 'Refresh Dashboard',
            onPressed: () {
              context.read<DashboardCubit>().loadDashboard(
                    userId: widget.userId,
                  );
            },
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
          ],
        ),
      ),
    );
  }
}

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
