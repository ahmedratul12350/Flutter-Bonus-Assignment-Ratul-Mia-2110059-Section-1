import 'package:ratul_student_management/firebase_options.dart';
import 'package:ratul_student_management/provider/counter_provider.dart';
import 'package:ratul_student_management/provider/student_management_provider.dart';
import 'package:ratul_student_management/screens/main_app_home.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const IUBApp());
}

class IUBApp extends StatelessWidget {
  const IUBApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => StudentManagementProvider(),
        ),
        ChangeNotifierProvider(create: (context) => CounterProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6B55C7)),
          scaffoldBackgroundColor: const Color(0xFFF7F7FB),
          appBarTheme: const AppBarTheme(centerTitle: false),
        ),
        home: const MainAppHome(),
      ),
    );
  }
}
