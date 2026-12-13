import 'package:flutter/material.dart';
import 'package:project_management_app/features/auth/domain/usecase/logout_user.dart';

import '../../../../core/di/injection_container.dart';
import '../../../auth/presentation/manager/cubit/auth_session_cubit.dart';
import '../../../auth/presentation/manager/cubit/auth_session_state.dart';
import '../../../auth/presentation/manager/cubit/auth_cubit.dart';
import '../../../workspace/presentation/views/workspaces_view.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final sessionState = sl<AuthSessionCubit>().state;

    final userName = sessionState is SessionAuthenticated
        ? sessionState.user.name
        : 'User';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Manager'),
        actions: [
          IconButton(
          onPressed: () async {
  await sl<LogoutUser>()();
},
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'Welcome, $userName!',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const Expanded(
            child: WorkspacesView(),
          ),
        ],
      ),
    );
  }
}