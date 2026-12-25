import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:project_management_app/features/dashboard/data/datasource/dashboard_activity_remote_data_source.dart';
import 'package:project_management_app/features/dashboard/data/datasource/dashboard_remote_data_source.dart';
import 'package:project_management_app/features/dashboard/data/repositories/dashboard_activity_repository_impl.dart';
import 'package:project_management_app/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:project_management_app/features/dashboard/domain/repositories/dashboard_activity_repository.dart';
import 'package:project_management_app/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:project_management_app/features/dashboard/domain/usecases/create_dashboard_activity_usecase.dart';
import 'package:project_management_app/features/dashboard/domain/usecases/get_dashboard_stats_usecase.dart';
import 'package:project_management_app/features/dashboard/domain/usecases/get_recent_activities_usecase.dart';
import 'package:project_management_app/features/dashboard/presentation/manager/cubit/dashboard_activity_cubit.dart';
import 'package:project_management_app/features/dashboard/presentation/manager/cubit/dashboard_cubit.dart';

import 'package:project_management_app/features/projects/data/data/project_remote_data_source.dart';
import 'package:project_management_app/features/projects/data/repositories_impl/project_repository_impl.dart';
import 'package:project_management_app/features/projects/domain/repo/project_repository.dart';
import 'package:project_management_app/features/projects/domain/usecase/create_project_usecase.dart';
import 'package:project_management_app/features/projects/domain/usecase/delete_project_usecase.dart';
import 'package:project_management_app/features/projects/domain/usecase/get_workspace_projects_usecase.dart';
import 'package:project_management_app/features/projects/presentation/manager/cubit/project_cubit.dart';
import 'package:project_management_app/features/tasks/data/data/comment_remote_data_source.dart';

import 'package:project_management_app/features/tasks/data/data/task_remote_data_source.dart';
import 'package:project_management_app/features/tasks/data/repositories/comment_repository_impl.dart';
import 'package:project_management_app/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:project_management_app/features/tasks/domain/repositories/comment_repository.dart';
import 'package:project_management_app/features/tasks/domain/repositories/task_repository.dart';
import 'package:project_management_app/features/tasks/domain/usecases/comment_usecases.dart';
import 'package:project_management_app/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:project_management_app/features/tasks/domain/usecases/delete_task_usecase.dart';
import 'package:project_management_app/features/tasks/domain/usecases/get_project_tasks_usecase.dart';
import 'package:project_management_app/features/tasks/domain/usecases/update_task_status_usecase.dart';
import 'package:project_management_app/features/tasks/presentation/manager/cubit/comment_cubit.dart';
import 'package:project_management_app/features/tasks/presentation/manager/cubit/task_cubit.dart';

import 'package:project_management_app/features/team/data/datasources/team_remote_data_source.dart';
import 'package:project_management_app/features/team/data/repositories/team_repository_impl.dart';
import 'package:project_management_app/features/team/domain/repositories/team_repository.dart';
import 'package:project_management_app/features/team/domain/usecase/get_workspace_members_usecase.dart';
import 'package:project_management_app/features/team/domain/usecase/send_workspace_invitation_usecase.dart';
import 'package:project_management_app/features/team/domain/usecase/get_my_invitations_usecase.dart';
import 'package:project_management_app/features/team/domain/usecase/accept_workspace_invitation_usecase.dart';
import 'package:project_management_app/features/team/domain/usecase/add_workspace_member_usecase.dart';
import 'package:project_management_app/features/team/presentation/manager/cubit/team_cubit.dart';
import 'package:project_management_app/features/workspace/domain/usecases/delete_workspace_usecase.dart';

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

  // Auth

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(
      firebaseAuth: sl(),
      firestore: sl(),
    ),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
    ),
  );

  sl.registerLazySingleton(() => RegisterUser(sl()));
  sl.registerLazySingleton(() => LoginUser(sl()));
  sl.registerLazySingleton(() => LogoutUser(sl()));

  sl.registerFactory(
    () => AuthCubit(
      registerUser: sl(),
      loginUser: sl(),
      logoutUser: sl(),
    ),
  );

  sl.registerLazySingleton(
    () => AuthSessionCubit(repository: sl()),
  );

 
// Workspace

sl.registerLazySingleton<WorkspaceRemoteDataSource>(
  () => WorkspaceRemoteDataSource(firestore: sl()),
);

sl.registerLazySingleton<WorkspaceRepository>(
  () => WorkspaceRepositoryImpl(remoteDataSource: sl()),
);

sl.registerLazySingleton(() => CreateWorkspaceUsecase(sl()));
sl.registerLazySingleton(() => GetUserWorkspacesUsecase(sl()));
sl.registerLazySingleton(() => DeleteWorkspaceUsecase(sl()));

sl.registerFactory<WorkspaceCubit>(
  () => WorkspaceCubit(
    createWorkspace: sl(),
    getUserWorkspaces: sl(),
    deleteWorkspace: sl(),
  ),
);

  // Projects

  sl.registerLazySingleton<ProjectRemoteDataSource>(
    () => ProjectRemoteDataSource(firestore: sl()),
  );

  sl.registerLazySingleton<ProjectRepository>(
    () => ProjectRepositoryImpl(remoteDataSource: sl()),
  );

  sl.registerLazySingleton(() => CreateProjectUsecase(sl()));
  sl.registerLazySingleton(() => GetWorkspaceProjectsUsecase(sl()));
  sl.registerLazySingleton(()=> DeleteProjectUsecase(sl()));

 
  sl.registerFactory<ProjectCubit>(
  () => ProjectCubit(
    createProject: sl(),
    getWorkspaceProjects: sl(),
    deleteProject: sl(),
    createDashboardActivity: sl(),
  ),
);

  // Tasks

  sl.registerLazySingleton<TaskRemoteDataSource>(
    () => TaskRemoteDataSource(firestore: sl()),
  );

  sl.registerLazySingleton<TaskRepository>(
    () => TaskRepositoryImpl(remoteDataSource: sl()),
  );

  sl.registerLazySingleton(() => CreateTaskUsecase(sl()));
  sl.registerLazySingleton(() => GetProjectTasksUsecase(sl()));
  sl.registerLazySingleton(() => UpdateTaskStatusUsecase(sl()));
  sl.registerLazySingleton<DeleteTaskUseCase>(
  () => DeleteTaskUseCase(sl()),
);


  sl.registerFactory<TaskCubit>(
  () => TaskCubit(
    createTask: sl(),
    getProjectTasks: sl(),
    updateTaskStatus: sl(),
    deleteTask: sl(),
    createDashboardActivity: sl(),
  ),
);
    // Comments & Replies

  sl.registerLazySingleton<CommentRemoteDataSource>(
    () => CommentRemoteDataSource(firestore: sl()),
  );

  sl.registerLazySingleton<CommentRepository>(
    () => CommentRepositoryImpl(
      remoteDataSource: sl(),
    ),
  );

  // Comment Use Cases

  sl.registerLazySingleton(() => AddComment(sl()));
  sl.registerLazySingleton(() => GetComments(sl()));
  sl.registerLazySingleton(() => DeleteComment(sl()));

 sl.registerFactory<CommentCubit>(
  () => CommentCubit(
    addComment: sl(),
    getComments: sl(),
    deleteComment: sl(),
    addCommentReply: sl(),
    getCommentReplies: sl(),
    deleteCommentReply: sl(), createDashboardActivity:sl() ,
  ),
);

  // Reply Use Cases

  sl.registerLazySingleton(() => AddCommentReply(sl()));
  sl.registerLazySingleton(() => GetCommentReplies(sl()));
  sl.registerLazySingleton(() => DeleteCommentReply(sl()));


 
  // Team

  sl.registerLazySingleton<TeamRemoteDataSource>(
    () => TeamRemoteDataSource(firestore: sl()),
  );

  sl.registerLazySingleton<TeamRepository>(
    () => TeamRepositoryImpl(remoteDataSource: sl()),
  );

  sl.registerLazySingleton(() => GetWorkspaceMembersUsecase(sl()));
  sl.registerLazySingleton(() => SendWorkspaceInvitationUsecase(sl()));
  sl.registerLazySingleton(() => GetMyInvitationsUsecase(sl()));
  sl.registerLazySingleton(() => AcceptWorkspaceInvitationUsecase(sl()));

  sl.registerLazySingleton(
    () => AddWorkspaceMemberUsecase(sl()),
  );

 sl.registerFactory<TeamCubit>(
  () => TeamCubit(
    getWorkspaceMembers: sl(),
    addWorkspaceMember: sl(),
    getMyInvitations: sl(),
    acceptWorkspaceInvitation: sl(),
  ),
);
// Dashboard

sl.registerLazySingleton<DashboardRemoteDataSource>(
  () => DashboardRemoteDataSource(firestore: sl()),
);

sl.registerLazySingleton<DashboardRepository>(
  () => DashboardRepositoryImpl(remoteDataSource: sl()),
);

sl.registerLazySingleton(
  () => GetDashboardStatsUsecase(sl()),
);

sl.registerFactory<DashboardCubit>(
  () => DashboardCubit(getDashboardStats: sl()),
);
// Dashboard Activity

sl.registerLazySingleton<DashboardActivityRemoteDataSource>(
  () => DashboardActivityRemoteDataSource(firestore: sl()),
);

sl.registerLazySingleton<DashboardActivityRepository>(
  () => DashboardActivityRepositoryImpl(
    remoteDataSource: sl(),
  ),
);

sl.registerLazySingleton(
  () => GetRecentActivitiesUsecase(sl()),
);

sl.registerFactory<DashboardActivityCubit>(
  () => DashboardActivityCubit(
    getRecentActivities: sl(),
  ),
);
sl.registerLazySingleton(
  () => CreateDashboardActivityUsecase(sl()),
);
}