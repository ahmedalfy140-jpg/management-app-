
import 'package:go_router/go_router.dart';

import 'package:project_management_app/features/auth/presentation/views/login_view.dart';
import 'package:project_management_app/features/auth/presentation/views/register_view.dart';

class AppRouter {
  static const login='/login';
  static const register ='/register'; 

  static final router=GoRouter(
      initialLocation: login,

    routes: [
     
      GoRoute(path: login,name: 'login',builder: ((context, state) => LoginView())),
      GoRoute(path: register,name: 'register',builder: (context,state)=>RegisterView() )

      
    ], 
  );
}
