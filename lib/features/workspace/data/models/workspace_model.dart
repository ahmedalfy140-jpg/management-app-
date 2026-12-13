import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:project_management_app/features/workspace/domain/entities/workspace_entity.dart';



class WorkspaceModel extends WorkspaceEntity {
  const WorkspaceModel({
    required super.id,
    required super.name,
    required super.ownerId,
    required super.memberIds,
    required super.createdAt,
  });

  factory WorkspaceModel.fromFirestore(
    Map<String, dynamic> json,
    String id,
  ) {
    return WorkspaceModel(
      id: id,
      name: json['name'] as String? ?? '',
      ownerId: json['ownerId'] as String? ?? '',
      memberIds: List<String>.from(
        json['memberIds'] as List? ?? [],
      ),
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'ownerId': ownerId,
      'memberIds': memberIds,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}