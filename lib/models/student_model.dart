class StudentModel {
  final int id;
  final String name;
  final String department;
  final double cgpa;

  const StudentModel({
    required this.id,
    required this.name,
    required this.department,
    required this.cgpa,
  });

  /// Converts this student into a Firestore-compatible map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name.trim(),
      'department': department.trim(),
      'cgpa': cgpa,
    };
  }

  /// Creates a student from a Firestore document's data.
  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      id: (map['id'] as num).toInt(),
      name: map['name'] as String? ?? '',
      department: map['department'] as String? ?? '',
      cgpa: (map['cgpa'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  String toString() =>
      'ID: $id, Name: $name, Department: $department, CGPA: $cgpa';
}
