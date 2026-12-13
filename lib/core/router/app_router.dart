
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/manager/cubit/auth_session_cubit.dart';
import '../../features/auth/presentation/manager/cubit/auth_session_state.dart';
import '../../features/auth/presentation/views/login_view.dart';
import '../../features/auth/presentation/views/register_view.dart';
import '../../features/auth/presentation/views/session_error_view.dart';
import '../../features/auth/presentation/views/splash_view.dart';
import '../../features/dashboard/presentation/views/dashboard_view.dart';
import '../di/injection_container.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

class AppRouter {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const dashboard = '/dashboard';
  static const sessionError = '/session-error';

  static final _sessionCubit = sl<AuthSessionCubit>();

  static final router = GoRouter(
    initialLocation: splash,
    refreshListenable: GoRouterRefreshStream(_sessionCubit.stream),
    redirect: (context, state) {
      final sessionState = _sessionCubit.state;
      final location = state.matchedLocation;

      final isAuthRoute = location == login || location == register;

      if (sessionState is SessionLoading) {
        return location == splash ? null : splash;
      }

      if (sessionState is SessionAuthenticated) {
        return isAuthRoute || location == splash ? dashboard : null;
      }

      if (sessionState is SessionUnauthenticated) {
        return isAuthRoute ? null : login;
      }

      if (sessionState is SessionFailure) {
        return location == sessionError ? null : sessionError;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: splash,
        builder: (context, state) => const SplashView(),
      ),
      GoRoute(
        path: login,
        builder: (context, state) => const LoginView(),
      ),
      GoRoute(
        path: register,
        builder: (context, state) => const RegisterView(),
      ),
      GoRoute(
        path: dashboard,
        builder: (context, state) => const DashboardView(),
      ),
      GoRoute(
        path: sessionError,
        builder: (context, state) => const SessionErrorView(),
      ),
    ],
  );
}
