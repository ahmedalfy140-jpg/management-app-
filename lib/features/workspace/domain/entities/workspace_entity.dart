import 'package:equatable/equatable.dart';

class WorkspaceEntity extends Equatable {
  const WorkspaceEntity({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.memberIds,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String ownerId;
  final List<String> memberIds;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, name, ownerId, memberIds, createdAt];
}
