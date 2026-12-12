
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/app_user.dart';

class AuthUserModel extends AppUser {
  const AuthUserModel({
    required super.id,
    required super.name,
    required super.email,
    super.photoUrl,
  });

  factory AuthUserModel.fromFirebaseUser(User user) {
    return AuthUserModel(
      id: user.uid,
      name: user.displayName ?? '',
      email: user.email ?? '',
      photoUrl: user.photoURL,
    );
  }

  factory AuthUserModel.fromFirestore(
    Map<String, dynamic> json,
    String id,
  ) {
    return AuthUserModel(
      id: id,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      photoUrl: json['photoUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': id,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
    };
  }
}
