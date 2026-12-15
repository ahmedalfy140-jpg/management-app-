import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:project_management_app/core/theme/app_theme.dart';
import 'package:project_management_app/features/workspace/presentation/manager/cubit/workspace_cubit.dart';

import 'core/di/injection_container.dart';
import 'core/router/app_router.dart';
import 'features/auth/presentation/manager/cubit/auth_session_cubit.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await setupDependencies();

  sl<AuthSessionCubit>().startListening();
print(
  'WorkspaceCubit registered: ${sl.isRegistered<WorkspaceCubit>()}',
);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Task Manager',
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router,
    );
  }
}
