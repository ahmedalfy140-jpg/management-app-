import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:project_management_app/features/projects/domain/entities/projects_intities.dart';

class ProjectModel extends Project {
  const ProjectModel({
    required super.id,
    required super.workspaceId,
    required super.name,
    required super.description,
    required super.ownerId,
    required super.createdAt,
  });
  factory ProjectModel.fromFirestore(Map<String, dynamic> json, String id) {
    return ProjectModel(
      id: id,
      workspaceId: json['workspaceid'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      ownerId: json['ownerId'] as String? ?? '',
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
