import 'package:flutter/material.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({
    super.key,
    required this.onHomeTap,
    required this.onStudentsTap,
    required this.onAddStudentTap,
    required this.onCounterTap,
  });

  final VoidCallback onHomeTap;
  final VoidCallback onStudentsTap;
  final VoidCallback onAddStudentTap;
  final VoidCallback onCounterTap;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF5542A8), Color(0xFF8A65D6)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(radius: 25, backgroundColor: Colors.white24, child: Icon(Icons.school_rounded, color: Colors.white, size: 27)),
                  SizedBox(height: 14),
                  Text('Student Management', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                  SizedBox(height: 4),
                  Text('Ratul Mia • 2110059 • Section 1', style: TextStyle(color: Colors.white70, fontSize: 11)),
                ],
              ),
            ),
            const Padding(padding: EdgeInsets.fromLTRB(18, 22, 18, 8), child: Text('MENU', style: TextStyle(fontSize: 11, letterSpacing: 1.2, color: Color(0xFF898597), fontWeight: FontWeight.w700))),
            _DrawerItem(icon: Icons.dashboard_outlined, title: 'Dashboard', onTap: onHomeTap),
            _DrawerItem(icon: Icons.people_alt_outlined, title: 'Student records', onTap: onStudentsTap),
            _DrawerItem(icon: Icons.person_add_alt_1_outlined, title: 'Add student', onTap: onAddStudentTap),
            _DrawerItem(icon: Icons.exposure_plus_1_rounded, title: 'Counter demo', onTap: onCounterTap),
            const Spacer(),
            const Divider(height: 1),
            const Padding(padding: EdgeInsets.all(18), child: Text('Firebase • Cloud Firestore', style: TextStyle(color: Color(0xFF898597), fontSize: 12))),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({required this.icon, required this.title, required this.onTap});
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon, color: const Color(0xFF6653B5)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF383548))),
        onTap: onTap,
        dense: true,
      );
}
