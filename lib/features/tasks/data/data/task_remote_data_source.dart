
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/task.dart';
import '../models/task_model.dart';

class TaskRemoteDataSource {
  TaskRemoteDataSource({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _tasks =>
      _firestore.collection('tasks');

  Future<TaskModel> createTask({
    required String projectId,
    required String workspaceId,
    required String title,
    required String description,
    required TaskPriority priority,
    required String createdBy,
    String? assigneeId,
    DateTime? dueDate,
  }) async {
    final document = _tasks.doc();

    final taskData = {
      'projectId': projectId,
      'workspaceId': workspaceId,
      'title': title.trim(),
      'description': description.trim(),
      'status': TaskStatus.todo.name,
      'priority': priority.name,
      'createdBy': createdBy,
      'assigneeId': assigneeId,
      'dueDate': dueDate == null
          ? null
          : Timestamp.fromDate(dueDate),
      'createdAt': FieldValue.serverTimestamp(),
    };

    await document.set(taskData);

    final snapshot = await document.get();

    return TaskModel.fromFirestore(
      snapshot.data()!,
      snapshot.id,
    );
  }

  Stream<List<TaskModel>> getProjectTasks(String projectId) {
    return _tasks
        .where('projectId', isEqualTo: projectId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((document) {
        return TaskModel.fromFirestore(
          document.data(),
          document.id,
        );
      }).toList();
    });
  }
}
