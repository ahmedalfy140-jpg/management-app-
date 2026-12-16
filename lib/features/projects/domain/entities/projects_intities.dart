
import 'package:equatable/equatable.dart';

class Project extends Equatable {
  const Project({
    required this.id,
    required this.workspaceId,
    required this.name,
    required this.description,
    required this.ownerId,
    required this.createdAt,
  });

  final String id;
  final String workspaceId;
  final String name;
  final String description;
  final String ownerId;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        id,
        workspaceId,
        name,
        description,
        ownerId,
        createdAt,
      ];
}
