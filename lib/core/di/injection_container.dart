
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:project_management_app/features/projects/data/data/project_remote_data_source.dart';
import 'package:project_management_app/features/projects/data/repositories_impl/project_repository_impl.dart';
import 'package:project_management_app/features/projects/domain/repo/project_repository.dart';
import 'package:project_management_app/features/projects/domain/usecase/create_project_usecase.dart';
import 'package:project_management_app/features/projects/domain/usecase/get_workspace_projects_usecase.dart';
import 'package:project_management_app/features/projects/presentation/manager/cubit/project_cubit.dart';
import 'package:project_management_app/features/tasks/data/data/task_remote_data_source.dart';
import 'package:project_management_app/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:project_management_app/features/tasks/domain/repositories/task_repository.dart';
import 'package:project_management_app/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:project_management_app/features/tasks/domain/usecases/get_project_tasks_usecase.dart';
import 'package:project_management_app/features/tasks/domain/usecases/update_task_status_usecase.dart';
import 'package:project_management_app/features/tasks/presentation/manager/cubit/task_cubit.dart';
import 'package:project_management_app/features/team/data/datasources/team_remote_data_source.dart';
import 'package:project_management_app/features/team/data/repositories/team_repository_impl.dart';
import 'package:project_management_app/features/team/domain/repositories/team_repository.dart';
import 'package:project_management_app/features/team/domain/usecase/get_workspace_members_usecase.dart';
import 'package:project_management_app/features/team/presentation/manager/cubit/team_cubit.dart';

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

  // Projects Data Source

sl.registerLazySingleton<ProjectRemoteDataSource>(
  () => ProjectRemoteDataSource(
    firestore: sl(),
  ),
);

// Projects Repository

sl.registerLazySingleton<ProjectRepository>(
  () => ProjectRepositoryImpl(
    remoteDataSource: sl(),
  ),
);

// Projects Use Cases

sl.registerLazySingleton(
  () => CreateProjectUsecase(sl()),
);

sl.registerLazySingleton(
  () => GetWorkspaceProjectsUsecase(sl()),
);

// Project Cubit

sl.registerFactory<ProjectCubit>(
  () => ProjectCubit(
    createProject: sl(),
    getWorkspaceProjects: sl(),
  ),
);

// Tasks
sl.registerLazySingleton<TaskRemoteDataSource>(
  () => TaskRemoteDataSource(firestore: sl()),
);

sl.registerLazySingleton<TaskRepository>(
  () => TaskRepositoryImpl(remoteDataSource: sl()),
);

sl.registerLazySingleton(
  () => CreateTaskUsecase(sl()),
);

sl.registerLazySingleton(
  () => GetProjectTasksUsecase(sl()),
);

sl.registerFactory<TaskCubit>(
  () => TaskCubit(
    createTask: sl(),
    getProjectTasks: sl(), updateTaskStatus: sl(),
  ),
);

sl.registerLazySingleton(
  () => UpdateTaskStatusUsecase(sl()),
);

// Team Feature

sl.registerLazySingleton<TeamRemoteDataSource>(
  () => TeamRemoteDataSource(firestore: sl(), functions: sl()),
);

sl.registerLazySingleton<TeamRepository>(
  () => TeamRepositoryImpl(remoteDataSource: sl()),
);

sl.registerLazySingleton(
  () => GetWorkspaceMembersUsecase(sl()),
);
sl.registerFactory<TeamCubit>(
  () => TeamCubit(
    getWorkspaceMembers: sl(),
  ),
);
sl.registerLazySingleton<FirebaseFunctions>(
  () => FirebaseFunctions.instance,
);
}
