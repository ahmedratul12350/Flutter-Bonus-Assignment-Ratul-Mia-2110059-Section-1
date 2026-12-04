import 'package:flutter_test/flutter_test.dart';
import 'package:ratul_student_management/models/student_model.dart';

void main() {
  group('StudentModel', () {
    test('converts to and from Firestore map', () {
      const student = StudentModel(
        id: 2110059,
        name: 'Ratul Mia',
        department: 'CSE',
        cgpa: 3.75,
      );

      final restored = StudentModel.fromMap(student.toMap());

      expect(restored.id, student.id);
      expect(restored.name, student.name);
      expect(restored.department, student.department);
      expect(restored.cgpa, student.cgpa);
    });
  });
}
