import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final AuthRemoteDataSource _remoteDataSource;

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final firebaseUser = await _remoteDataSource.register(
      name: name,
      email: email,
      password: password,
    );

    final userData =
        await _remoteDataSource.getUserProfile(firebaseUser.uid);

    if (userData == null) {
      throw Exception('User profile not found');
    }

    return AuthUserModel.fromFirestore(
      userData,
      firebaseUser.uid,
    );
  }

  @override
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final firebaseUser = await _remoteDataSource.login(
      email: email,
      password: password,
    );

    final userData =
        await _remoteDataSource.getUserProfile(firebaseUser.uid);

    if (userData == null) {
      throw Exception('User profile not found');
    }

    return AuthUserModel.fromFirestore(
      userData,
      firebaseUser.uid,
    );
  }

  @override
  Future<void> logout() async {
    await _remoteDataSource.logout();
  }
}