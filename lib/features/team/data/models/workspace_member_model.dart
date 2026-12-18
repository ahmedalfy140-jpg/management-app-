
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:project_management_app/features/team/domain/entities/workspace_member.dart';

class WorkspaceMemberModel extends WorkspaceMember {
  const WorkspaceMemberModel({
    required super.id,
    required super.name,
    required super.email,
    super.photoUrl,
  });

  factory WorkspaceMemberModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data() ?? {};

    return WorkspaceMemberModel(
      id: document.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
    };
  }
}
