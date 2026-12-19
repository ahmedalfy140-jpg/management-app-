import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project_management_app/features/auth/domain/usecase/login_user.dart';
import 'package:project_management_app/features/auth/domain/usecase/logout_user.dart';
import 'package:project_management_app/features/auth/domain/usecase/register_user.dart';

import '../../../domain/entities/app_user.dart';

import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required RegisterUser registerUser,
    required LoginUser loginUser,
    required LogoutUser logoutUser,
  }) : _registerUser = registerUser,
       _loginUser = loginUser,
       _logoutUser = logoutUser,
       super(const AuthInitial());

  final RegisterUser _registerUser;
  final LoginUser _loginUser;
  final LogoutUser _logoutUser;

  AppUser? currentUser;

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    emit(const AuthLoading());

    try {
      final user = await _registerUser(
        name: name,
        email: email,
        password: password,
      );

      currentUser = user;
      emit(AuthSuccess(user));
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> login({required String email, required String password}) async {
    emit(const AuthLoading());

    try {
      final user = await _loginUser(email: email, password: password);

      currentUser = user;
      if (!isClosed) emit(AuthSuccess(user));
    } catch (e) {
      if (!isClosed) emit(AuthFailure(e.toString()));
    }
  }

  Future<void> logout() async {
    emit(const AuthLoading());

    try {
      await _logoutUser();

      currentUser = null;
      if (!isClosed) emit(const AuthLogoutSuccess());
    } catch (e) {
      if (!isClosed) emit(AuthFailure(e.toString()));
    }
  }
}
