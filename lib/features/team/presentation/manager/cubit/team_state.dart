import 'package:equatable/equatable.dart';
import 'package:project_management_app/features/team/domain/entities/workspace_member.dart';

abstract class TeamState extends Equatable {
  const TeamState();

  @override
  List<Object?> get props => [];
}

class TeamInitial extends TeamState {
  const TeamInitial();
}

class TeamLoading extends TeamState {
  const TeamLoading();
}

class TeamLoaded extends TeamState {
  const TeamLoaded(this.members);

  final List<WorkspaceMember> members;

  @override
  List<Object?> get props => [members];
}

class TeamFailure extends TeamState {
  const TeamFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}