
import 'package:equatable/equatable.dart';

import '../../../domain/entities/app_user.dart';

abstract class AuthSessionState extends Equatable {
  const AuthSessionState();

  @override
  List<Object?> get props => [];
}

class SessionLoading extends AuthSessionState {
  const SessionLoading();
}

class SessionAuthenticated extends AuthSessionState {
  const SessionAuthenticated(this.user);

  final AppUser user;

  @override
  List<Object?> get props => [user];
}

class SessionUnauthenticated extends AuthSessionState {
  const SessionUnauthenticated();
}

class SessionFailure extends AuthSessionState {
  const SessionFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
