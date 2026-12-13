
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:project_management_app/features/auth/domain/usecase/login_user.dart';
import 'package:project_management_app/features/auth/domain/usecase/logout_user.dart';
import 'package:project_management_app/features/auth/domain/usecase/register_user.dart';
import 'package:project_management_app/features/auth/presentation/manager/cubit/auth_session_cubit.dart';
import 'package:project_management_app/features/workspace/domain/usecases/create_workspace_usecase.dart';
import 'package:project_management_app/features/workspace/domain/usecases/get_user_workspaces_usecase.dart';
import '../../features/workspace/data/datasources/workspace_remote_data_source.dart';
import '../../features/workspace/data/repositories/workspace_repository_impl.dart';
import '../../features/workspace/domain/repositories/workspace_repository.dart';

import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';

import '../../features/auth/presentation/manager/cubit/auth_cubit.dart';

final sl = GetIt.instance;

Future<void> setupDependencies() async {
  // External dependencies

  sl.registerLazySingleton<FirebaseAuth>(
    () => FirebaseAuth.instance,
  );

  sl.registerLazySingleton<FirebaseFirestore>(
    () => FirebaseFirestore.instance,
  );

  // Data sources

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(
      firebaseAuth: sl(),
      firestore: sl(),
    ),
  );

  // Repositories

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
    ),
  );

  // Use cases

  sl.registerLazySingleton(
    () => RegisterUser(sl()),
  );

  sl.registerLazySingleton(
    () => LoginUser(sl()),
  );

  sl.registerLazySingleton(
    () => LogoutUser(sl()),
  );

  // Cubit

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
// Workspace
sl.registerLazySingleton<WorkspaceRemoteDataSource>(
  () => WorkspaceRemoteDataSource(
    firestore: sl(),
  ),
);

sl.registerLazySingleton<WorkspaceRepository>(
  () => WorkspaceRepositoryImpl(
    remoteDataSource: sl(),
  ),
);

sl.registerLazySingleton(
  () => CreateWorkspaceUsecase(sl()),
);

sl.registerLazySingleton(
  () => GetUserWorkspacesUsecase(sl()),
);
}
