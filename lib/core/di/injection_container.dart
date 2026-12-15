
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecase/login_user.dart';
import '../../features/auth/domain/usecase/logout_user.dart';
import '../../features/auth/domain/usecase/register_user.dart';
import '../../features/auth/presentation/manager/cubit/auth_cubit.dart';
import '../../features/auth/presentation/manager/cubit/auth_session_cubit.dart';

import '../../features/workspace/data/datasources/workspace_remote_data_source.dart';
import '../../features/workspace/data/repositories/workspace_repository_impl.dart';
import '../../features/workspace/domain/repositories/workspace_repository.dart';
import '../../features/workspace/domain/usecases/create_workspace_usecase.dart';
import '../../features/workspace/domain/usecases/get_user_workspaces_usecase.dart';
import '../../features/workspace/presentation/manager/cubit/workspace_cubit.dart';

final sl = GetIt.instance;

Future<void> setupDependencies() async {
  // External dependencies

  sl.registerLazySingleton<FirebaseAuth>(
    () => FirebaseAuth.instance,
  );

  sl.registerLazySingleton<FirebaseFirestore>(
    () => FirebaseFirestore.instance,
  );

  // Auth Data Source

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(
      firebaseAuth: sl(),
      firestore: sl(),
    ),
  );

  // Auth Repository

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
    ),
  );

  // Auth Use Cases

  sl.registerLazySingleton(
    () => RegisterUser(sl()),
  );

  sl.registerLazySingleton(
    () => LoginUser(sl()),
  );

  sl.registerLazySingleton(
    () => LogoutUser(sl()),
  );

  // Auth Cubits

  sl.registerFactory(
    () => AuthCubit(
      registerUser: sl(),
      loginUser: sl(),
      logoutUser: sl(),
    ),
  );

  sl.registerLazySingleton(
    () => AuthSessionCubit(
      repository: sl(),
    ),
  );

  // Workspace Data Source

  sl.registerLazySingleton<WorkspaceRemoteDataSource>(
    () => WorkspaceRemoteDataSource(
      firestore: sl(),
    ),
  );

  // Workspace Repository

  sl.registerLazySingleton<WorkspaceRepository>(
    () => WorkspaceRepositoryImpl(
      remoteDataSource: sl(),
    ),
  );

  // Workspace Use Cases

  sl.registerLazySingleton(
    () => CreateWorkspaceUsecase(sl()),
  );

  sl.registerLazySingleton(
    () => GetUserWorkspacesUsecase(sl()),
  );

  // Workspace Cubit

  sl.registerFactory<WorkspaceCubit>(
    () => WorkspaceCubit(
      createWorkspace: sl(),
      getUserWorkspaces: sl(),
    ),
  );
}
