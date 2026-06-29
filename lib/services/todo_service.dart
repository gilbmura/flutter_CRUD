// lib/services/todo_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';

/// Handles all Firestore communication for the todos collection.
/// The UI never talks to Firestore directly; it goes through this service.
class TodoService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final CollectionReference _todosCollection =
      _firestore.collection('todos');

  // CREATE - add a new todo document
  static Future<DocumentReference> addTodo(String task) async {
    return await _todosCollection.add({
      'task': task,
      'completed': false,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // READ - real-time stream of todos, newest first
  static Stream<QuerySnapshot> getTodosStream() {
    return _todosCollection
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // UPDATE - flip the completed status of one todo
  static Future<void> toggleTodo(String id, bool currentStatus) async {
    await _todosCollection.doc(id).update({
      'completed': !currentStatus,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // UPDATE - change the text of one todo
  static Future<void> updateTodo(String id, String newTask) async {
    await _todosCollection.doc(id).update({
      'task': newTask,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // DELETE - remove one todo
  static Future<void> deleteTodo(String id) async {
    await _todosCollection.doc(id).delete();
  }

  // BONUS - delete every completed todo in a single atomic batch
  static Future<void> deleteCompletedTodos() async {
    final querySnapshot =
        await _todosCollection.where('completed', isEqualTo: true).get();

    final batch = _firestore.batch();
    for (final doc in querySnapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
