
import 'package:equatable/equatable.dart';
import 'package:project_management_app/features/projects/domain/entities/projects_intities.dart';


abstract class ProjectState extends Equatable {
  const ProjectState();

  @override
  List<Object?> get props => [];
}

class ProjectInitial extends ProjectState {
  const ProjectInitial();
}

class ProjectsLoading extends ProjectState {
  const ProjectsLoading();
}

class ProjectOperationLoading extends ProjectState {
  const ProjectOperationLoading();
}

class ProjectsLoaded extends ProjectState {
  const ProjectsLoaded(this.projects);

  final List<Project> projects;

  @override
  List<Object?> get props => [projects];
}

class ProjectCreated extends ProjectState {
  const ProjectCreated(this.project);

  final Project project;

  @override
  List<Object?> get props => [project];
}

class ProjectFailure extends ProjectState {
  const ProjectFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
