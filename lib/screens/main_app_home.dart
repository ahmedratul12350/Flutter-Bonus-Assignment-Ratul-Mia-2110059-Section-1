import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ratul_student_management/models/student_model.dart';
import 'package:ratul_student_management/provider/student_management_provider.dart';
import 'package:ratul_student_management/screens/add_students_page.dart';
import 'package:ratul_student_management/screens/counter_page.dart';
import 'package:ratul_student_management/screens/student_list_page.dart';
import 'package:ratul_student_management/widgets/custom_drawer.dart';

class MainAppHome extends StatelessWidget {
  const MainAppHome({super.key});

  void _openPage(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final studentProvider = context.read<StudentManagementProvider>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Student Management', style: TextStyle(fontWeight: FontWeight.w700)),
            Text('IUB • CSE464', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400)),
          ],
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF242238),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      drawer: CustomDrawer(
        onHomeTap: () => Navigator.of(context).pop(),
        onStudentsTap: () {
          Navigator.of(context).pop();
          _openPage(context, const StudentListPage());
        },
        onAddStudentTap: () {
          Navigator.of(context).pop();
          _openPage(context, const AddStudentsPage());
        },
        onCounterTap: () {
          Navigator.of(context).pop();
          _openPage(context, const CounterPage());
        },
      ),
      body: StreamBuilder<List<StudentModel>>(
        stream: studentProvider.studentsStream,
        builder: (context, snapshot) {
          final students = snapshot.data ?? const <StudentModel>[];
          final totalStudents = students.length;
          final departments = students
              .map((student) => student.department.trim().toLowerCase())
              .where((department) => department.isNotEmpty)
              .toSet()
              .length;
          final averageCgpa = totalStudents == 0
              ? 0.0
              : students.fold<double>(0, (sum, student) => sum + student.cgpa) /
                  totalStudents;

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
            children: [
              _WelcomeBanner(
                totalStudents: totalStudents,
                isLoading: snapshot.connectionState == ConnectionState.waiting,
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Text('Overview', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  const Spacer(),
                  if (snapshot.hasError)
                    const Icon(Icons.cloud_off, color: Colors.redAccent, size: 20)
                  else
                    Icon(Icons.cloud_done_outlined, color: colors.primary, size: 20),
                  const SizedBox(width: 5),
                  Text(snapshot.hasError ? 'Offline / error' : 'Firestore live',
                      style: theme.textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant)),
                ],
              ),
              const SizedBox(height: 12),
              if (snapshot.hasError)
                _ErrorPanel(message: 'Student summary could not be loaded. Open Student List to see the full error.'),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: 'Total students',
                      value: snapshot.connectionState == ConnectionState.waiting ? '—' : '$totalStudents',
                      icon: Icons.groups_2_outlined,
                      tint: const Color(0xFFECE8FF),
                      iconColor: const Color(0xFF6B55C7),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      title: 'Departments',
                      value: snapshot.connectionState == ConnectionState.waiting ? '—' : '$departments',
                      icon: Icons.account_balance_outlined,
                      tint: const Color(0xFFE4F5EF),
                      iconColor: const Color(0xFF25866A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _StatCard(
                title: 'Average CGPA',
                value: snapshot.connectionState == ConnectionState.waiting ? '—' : averageCgpa.toStringAsFixed(2),
                subtitle: 'Calculated from current Firestore student records',
                icon: Icons.auto_graph_rounded,
                tint: const Color(0xFFFFF0E4),
                iconColor: const Color(0xFFD17A32),
                wide: true,
              ),
              const SizedBox(height: 26),
              Text('Quick actions', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              _ActionTile(
                icon: Icons.people_alt_outlined,
                title: 'View student records',
                subtitle: 'Browse live records and manage existing students',
                color: const Color(0xFF6B55C7),
                onTap: () => _openPage(context, const StudentListPage()),
              ),
              const SizedBox(height: 10),
              _ActionTile(
                icon: Icons.person_add_alt_1_rounded,
                title: 'Add a student',
                subtitle: 'Create a new student record in Cloud Firestore',
                color: const Color(0xFF25866A),
                onTap: () => _openPage(context, const AddStudentsPage()),
              ),
              const SizedBox(height: 10),
              _ActionTile(
                icon: Icons.exposure_plus_1_rounded,
                title: 'Open counter demo',
                subtitle: 'Try Provider state management: increment, decrement and reset',
                color: const Color(0xFFD17A32),
                onTap: () => _openPage(context, const CounterPage()),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFEAE8F0)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, color: Color(0xFF6B55C7)),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Student records are stored in Firebase Cloud Firestore. The overview and student list listen to live snapshots, so changes appear automatically.',
                        style: TextStyle(height: 1.45, color: Color(0xFF5E5B6D)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({required this.totalStudents, required this.isLoading});

  final int totalStudents;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5542A8), Color(0xFF8A65D6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: const Color(0xFF6952B8).withValues(alpha: 0.22), blurRadius: 22, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(30)),
            child: const Text('CSE464 • BONUS ASSIGNMENT', style: TextStyle(color: Colors.white, fontSize: 10, letterSpacing: 1.1, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 18),
          const Text('Welcome back, Ratul!', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 7),
          Text('Manage student information in one simple place.', style: TextStyle(color: Colors.white.withValues(alpha: 0.86), height: 1.4)),
          const SizedBox(height: 22),
          Row(
            children: [
              const Icon(Icons.cloud_done_rounded, color: Colors.white, size: 19),
              const SizedBox(width: 7),
              const Text('Connected to Firestore', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                child: Text(isLoading ? 'Loading…' : '$totalStudents students', style: const TextStyle(color: Color(0xFF5542A8), fontWeight: FontWeight.w800, fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.tint,
    required this.iconColor,
    this.subtitle,
    this.wide = false,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color tint;
  final Color iconColor;
  final String? subtitle;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFEAE8F0))),
      child: Row(
        children: [
          Container(width: 44, height: 44, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: iconColor)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, color: Color(0xFF777486), fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontSize: 22, color: Color(0xFF282538), fontWeight: FontWeight.w800)),
                if (wide && subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(subtitle!, style: const TextStyle(fontSize: 10, color: Color(0xFF9692A2))),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.title, required this.subtitle, required this.color, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFFEAE8F0))),
          child: Row(
            children: [
              Container(width: 46, height: 46, decoration: BoxDecoration(color: color.withValues(alpha: 0.11), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: color)),
              const SizedBox(width: 13),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF302D40))), const SizedBox(height: 4), Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF858192), height: 1.3))])),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFFAAA6B5)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFFFFEEEE), borderRadius: BorderRadius.circular(12)),
        child: Text(message, style: const TextStyle(color: Color(0xFF9B3434), fontSize: 12)),
      );
}
