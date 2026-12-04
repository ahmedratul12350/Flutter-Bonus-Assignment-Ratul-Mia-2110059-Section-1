import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ratul_student_management/models/student_model.dart';
import 'package:ratul_student_management/provider/student_management_provider.dart';

class AddStudentsPage extends StatefulWidget {
  const AddStudentsPage({super.key, this.student});

  final StudentModel? student;

  @override
  State<AddStudentsPage> createState() => _AddStudentsPageState();
}

class _AddStudentsPageState extends State<AddStudentsPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _idController = TextEditingController();
  final _cgpaController = TextEditingController();
  final _departmentController = TextEditingController();
  bool _isSaving = false;

  bool get _isEditing => widget.student != null;

  @override
  void initState() {
    super.initState();
    final student = widget.student;
    if (student != null) {
      _nameController.text = student.name;
      _idController.text = student.id.toString();
      _cgpaController.text = student.cgpa.toString();
      _departmentController.text = student.department;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    _cgpaController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final student = StudentModel(
      id: int.parse(_idController.text.trim()),
      name: _nameController.text.trim(),
      department: _departmentController.text.trim(),
      cgpa: double.parse(_cgpaController.text.trim()),
    );

    try {
      final provider =
          Provider.of<StudentManagementProvider>(context, listen: false);
      if (_isEditing) {
        await provider.updateStudent(student: student);
      } else {
        await provider.addStudent(student: student);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing
              ? 'Student updated successfully.'
              : 'Student added successfully.'),
        ),
      );
      Navigator.of(context).pop();
    } on FirebaseException catch (error) {
      if (!mounted) return;
      final message = error.code == 'already-exists'
          ? 'A student with this ID already exists.'
          : 'Firebase error: ${error.message ?? error.code}';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save student: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String? _requiredText(String? value, String field) {
    if (value == null || value.trim().isEmpty) return '$field is required.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Update Student' : 'Add Student'),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Student Name',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final required = _requiredText(value, 'Name');
                  if (required != null) return required;
                  if (value!.trim().length < 2) {
                    return 'Name must contain at least 2 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _idController,
                keyboardType: TextInputType.number,
                readOnly: _isEditing,
                decoration: const InputDecoration(
                  labelText: 'Student ID (7 digits)',
                  prefixIcon: Icon(Icons.badge),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || !RegExp(r'^\d{7}$').hasMatch(value)) {
                    return 'Enter a valid 7-digit student ID.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _cgpaController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'CGPA (0.00 - 4.00)',
                  prefixIcon: Icon(Icons.grade),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final cgpa = double.tryParse(value?.trim() ?? '');
                  if (cgpa == null || !cgpa.isFinite || cgpa < 0 || cgpa > 4) {
                    return 'Enter a CGPA between 0.00 and 4.00.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _departmentController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Department',
                  prefixIcon: Icon(Icons.school),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => _requiredText(value, 'Department'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveStudent,
                  icon: _isSaving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(_isEditing ? Icons.save : Icons.person_add),
                  label: Text(_isSaving
                      ? 'Saving...'
                      : _isEditing
                          ? 'Update Student'
                          : 'Save Student'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
