import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ratul_student_management/models/student_model.dart';
import 'package:ratul_student_management/provider/student_management_provider.dart';
import 'package:ratul_student_management/screens/add_students_page.dart';
import 'package:ratul_student_management/widgets/student_card.dart';

class StudentListPage extends StatelessWidget {
  const StudentListPage({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    StudentManagementProvider provider,
    StudentModel student,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete student?'),
        content: Text('Delete ${student.name} (${student.id}) permanently?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;
    try {
      await provider.deleteStudent(studentId: student.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student deleted successfully.')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete student: $error')),
      );
    }
  }

  void _openEdit(BuildContext context, StudentModel student) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddStudentsPage(student: student),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<StudentManagementProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student List'),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const AddStudentsPage(),
          ),
        ),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add),
        label: const Text('Add Student'),
      ),
      body: StreamBuilder<List<StudentModel>>(
        stream: provider.studentsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load students.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final students = snapshot.data ?? [];
          if (students.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.people_outline, size: 64, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('No students found.'),
                  Text('Tap "Add Student" to create your first record.'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 90),
            itemCount: students.length,
            itemBuilder: (context, index) {
              final student = students[index];
              return StudentCard(
                student: student,
                onEdit: () => _openEdit(context, student),
                onDelete: () => _confirmDelete(context, provider, student),
              );
            },
          );
        },
      ),
    );
  }
}
