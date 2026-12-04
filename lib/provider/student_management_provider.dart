import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:ratul_student_management/models/student_model.dart';

class StudentManagementProvider with ChangeNotifier {
  StudentManagementProvider({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _students =>
      _firestore.collection('students');

  /// Live student data. StreamBuilder listens to this stream on the list page.
  Stream<List<StudentModel>> get studentsStream {
    return _students.orderBy('name').snapshots().map(
          (snapshot) => snapshot.docs
              .map((document) => StudentModel.fromMap(document.data()))
              .toList(),
        );
  }

  /// Create: document ID is the student's 7-digit ID, preventing duplicate IDs.
  Future<void> addStudent({required StudentModel student}) async {
    final document = _students.doc(student.id.toString());
    await _firestore.runTransaction((transaction) async {
      final existing = await transaction.get(document);
      if (existing.exists) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'already-exists',
          message: 'A student with ID ${student.id} already exists.',
        );
      }
      transaction.set(document, {
        ...student.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Update the existing student's editable fields.
  Future<void> updateStudent({required StudentModel student}) async {
    await _students.doc(student.id.toString()).update({
      ...student.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Delete a student by ID.
  Future<void> deleteStudent({required int studentId}) async {
    await _students.doc(studentId.toString()).delete();
  }
}
