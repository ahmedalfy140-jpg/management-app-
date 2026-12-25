
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:project_management_app/core/di/injection_container.dart';
import 'package:project_management_app/features/auth/presentation/manager/cubit/auth_session_cubit.dart';
import 'package:project_management_app/features/auth/presentation/manager/cubit/auth_session_state.dart';
import 'package:project_management_app/features/projects/domain/entities/projects_intities.dart';
import 'package:project_management_app/features/tasks/domain/entities/task.dart';
import 'package:project_management_app/features/workspace/domain/entities/workspace_entity.dart';

import '../manager/cubit/task_cubit.dart';
import '../manager/cubit/task_state.dart';
import '../views/task_details_view.dart';
import '../widgets/create_task_dialog.dart';
import '../widgets/task_card.dart';

class TaskView extends StatelessWidget {
  const TaskView({
    super.key,
    required this.project,
    required this.workspace,
  });

  final Project project;
  final WorkspaceEntity workspace;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TaskCubit>()
        ..watchTasks(
          projectId: project.id,
          workspaceId: workspace.id,
        ),
      child: _TaskContent(
        project: project,
        workspace: workspace,
      ),
    );
  }
}

class _TaskContent extends StatefulWidget {
  const _TaskContent({
    required this.project,
    required this.workspace,
  });

  final Project project;
  final WorkspaceEntity workspace;

  @override
  State<_TaskContent> createState() => _TaskContentState();
}

class _TaskContentState extends State<_TaskContent> {
  Future<void> _showCreateTaskDialog() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => const CreateTaskDialog(),
    );

    if (!mounted || result == null) return;

    final sessionState = sl<AuthSessionCubit>().state;

    if (sessionState is! SessionAuthenticated) return;

   await context.read<TaskCubit>().createTask(
  projectId: widget.project.id,
  workspaceId: widget.workspace.id,
  title: result['title'] as String,
  description: result['description'] as String,
  priority: result['priority'] as TaskPriority,
  createdBy: sessionState.user.id,
  userName: sessionState.user.name,
);
  }

void _updateTaskStatus({
  required Task task,
  required TaskStatus status,
}) {
  final sessionState = sl<AuthSessionCubit>().state;

  if (sessionState is! SessionAuthenticated) return;

  context.read<TaskCubit>().updateTaskStatus(
    taskId: task.id,
    status: status,
    workspaceId: widget.workspace.id,
    userId: sessionState.user.id,
    userName: sessionState.user.name,
    taskName: task.title,
  );
}

  void _deleteTask (String taskId){
    context.read<TaskCubit>().deleteTask(taskId: taskId);
  }

  void _openTaskDetails(Task task) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TaskDetailsView(
          task: task,
          project: widget.project,
          workspace: widget.workspace,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.project.name),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateTaskDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Task'),
      ),
      body: BlocConsumer<TaskCubit, TaskState>(
        listener: (context, state) {
          if (state is TaskFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is TasksLoading ||
              state is TaskInitial || state is TaskOperationLoading
              ) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is TaskFailure) {
            return Center(
              child: Text(state.message),
            );
          }

          if (state is TasksLoaded) {
            return _buildKanbanBoard(state);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildKanbanBoard(TasksLoaded state) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildTaskColumn(
          title: 'To Do',
          status: TaskStatus.todo,
          tasks: state.tasks,
        ),
        const SizedBox(height: 24),
        _buildTaskColumn(
          title: 'In Progress',
          status: TaskStatus.inprogress,
          tasks: state.tasks,
        ),
        const SizedBox(height: 24),
        _buildTaskColumn(
          title: 'Done',
          status: TaskStatus.done,
          tasks: state.tasks,
        ),
      ],
    );
  }

  Widget _buildTaskColumn({
    required String title,
    required TaskStatus status,
    required List<Task> tasks,
  }) {
    final filteredTasks = tasks
        .where((task) => task.status == status)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 12,
              child: Text(
                '${filteredTasks.length}',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (filteredTasks.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'No tasks yet',
              style: TextStyle(color: Colors.grey),
            ),
          )
        else
          ...filteredTasks.map(
            (task) => TaskCard(
              task: task,
              onStatusChanged: (newStatus) {
                _updateTaskStatus(
                  task: task,
                  status: newStatus,
                );
              },
              onTap: () => _openTaskDetails(task), onDelete: ()=>_deleteTask(task.id),
            ),
          ),
      ],
    );
  }
}
