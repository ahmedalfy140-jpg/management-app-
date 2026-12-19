
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:project_management_app/core/theme/app_theme.dart';
import 'package:project_management_app/core/di/injection_container.dart';
import 'package:project_management_app/core/router/app_router.dart';

import 'package:project_management_app/features/auth/presentation/manager/cubit/auth_session_cubit.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await setupDependencies();

  sl<AuthSessionCubit>().startListening();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthSessionCubit>.value(
      value: sl<AuthSessionCubit>(),
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Task Manager',
        theme: AppTheme.lightTheme,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
