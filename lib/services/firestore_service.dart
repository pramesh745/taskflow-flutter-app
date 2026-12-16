import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> addTask(Map<String, dynamic> taskData) async {
    await _firestore.collection("tasks").add(taskData);
  }

  Future<void> testConnection() async {
    await addTask({
      "title": "Test Firebase Connection",
      "description": "Testing firestore from TaskFlow",
      "status": "pending",
      "priority": "high",
    });
  }
}
