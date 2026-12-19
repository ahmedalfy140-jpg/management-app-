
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

  Stream<List<TaskModel>> getProjectTasks({
    required String projectId,
    required String workspaceId,
  }) {
    return _tasks
        .where('projectId', isEqualTo: projectId)
        .where('workspaceId', isEqualTo: workspaceId)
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

  Future<void> updateTaskStatus({
    required String taskId,
    required TaskStatus status,
  }) async {
    await _tasks.doc(taskId).update({
      'status': status.name,
    });
  }

  // Delete Task and its Comments and Replies
  Future<void> deleteTask({
    required String taskId,
  }) async {
    final taskRef = _tasks.doc(taskId);

    final commentsRef = taskRef.collection('comments');

    final commentsSnapshot = await commentsRef.get();

    WriteBatch batch = _firestore.batch();
    int operationCount = 0;

    for (final commentDoc in commentsSnapshot.docs) {
      final repliesSnapshot =
          await commentDoc.reference.collection('replies').get();

      for (final replyDoc in repliesSnapshot.docs) {
        batch.delete(replyDoc.reference);
        operationCount++;

        if (operationCount == 499) {
          await batch.commit();
          batch = _firestore.batch();
          operationCount = 0;
        }
      }

      batch.delete(commentDoc.reference);
      operationCount++;

      if (operationCount == 499) {
        await batch.commit();
        batch = _firestore.batch();
        operationCount = 0;
      }
    }

    batch.delete(taskRef);
    operationCount++;

    if (operationCount > 0) {
      await batch.commit();
    }
  }
}
