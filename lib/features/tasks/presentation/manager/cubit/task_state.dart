
import 'package:equatable/equatable.dart';

import '../../../domain/entities/task.dart';

abstract class TaskState extends Equatable {
  const TaskState();

  @override
  List<Object?> get props => [];
}

class TaskInitial extends TaskState {
  const TaskInitial();
}

class TasksLoading extends TaskState {
  const TasksLoading();
}

class TaskOperationLoading extends TaskState {
  const TaskOperationLoading();
}

class TasksLoaded extends TaskState {
  const TasksLoaded(this.tasks);

  final List<Task> tasks;

  @override
  List<Object?> get props => [tasks];
}

class TaskCreated extends TaskState {
  const TaskCreated(this.task);

  final Task task;

  @override
  List<Object?> get props => [task];
}

class TaskFailure extends TaskState {
  const TaskFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
