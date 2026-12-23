import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:taskflow/models/task_model.dart';

class FirestoreService {
  final FirebaseFirestore _fireStore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> addTask(Task task) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception("User must be logged in to add a task");
    }

    await _fireStore
        .collection("users")
        .doc(user.uid)
        .collection("tasks")
        .doc(task.id)
        .set(task.toMap());
  }

  Future<List<Task>> getTasks() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception("User must be logged in to get tasks.");
    }

    final snapshot = await _fireStore
        .collection("users")
        .doc(user.uid)
        .collection("tasks")
        .get();

    return snapshot.docs.map((doc) {
      return Task.fromMap(doc.id, doc.data());
    }).toList();
  }

  Stream<List<Task>> getTasksStream() {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception("User must be logged in to get tasks.");
    }

    return _fireStore
        .collection("users")
        .doc(user.uid)
        .collection("tasks")
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return Task.fromMap(doc.id, doc.data());
          }).toList();
        });
  }

  Future<void> updateTask(Task task) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception("User must be logged in to update a task");
    }

    await _fireStore
        .collection("users")
        .doc(user.uid)
        .collection("tasks")
        .doc(task.id)
        .update(task.toMap());
  }

  Future<void> deleteTask(String taskId) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception("User must be logged in to delete a task");
    }

    await _fireStore
        .collection("users")
        .doc(user.uid)
        .collection("tasks")
        .doc(taskId)
        .delete();
  }
}
