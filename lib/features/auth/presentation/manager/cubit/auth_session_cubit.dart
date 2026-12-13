
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/repositories/auth_repository.dart';
import 'auth_session_state.dart';

class AuthSessionCubit extends Cubit<AuthSessionState> {
  AuthSessionCubit({
    required AuthRepository repository,
  })  : _repository = repository,
        super(const SessionLoading());

  final AuthRepository _repository;

  StreamSubscription? _subscription;

  void startListening() {
    _subscription?.cancel();

    emit(const SessionLoading());

    _subscription = _repository.authStateChanges.listen(
      (user) {
        if (user == null) {
          emit(const SessionUnauthenticated());
        } else {
          emit(SessionAuthenticated(user));
        }
      },
      onError: (error) {
        emit(SessionFailure(error.toString()));
      },
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
