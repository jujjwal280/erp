import 'package:erp/screens/drawer/academic_document.dart';
import 'package:erp/screens/drawer/mentor_card.dart';
//import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:erp/auth/signup.dart';
import 'package:erp/screens/home.dart';
import 'package:erp/screens/drawer/profile.dart';
import 'package:erp/ui/splash.dart';
import 'package:erp/auth/login.dart';
import 'screens/drawer/datesheet.dart';
import 'screens/drawer/feedback.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/drawer/marks.dart';
import 'screens/drawer/time_table.dart';



void main() async {

  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkMode = true;

  void _toggleThemeMode() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3B4F47),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C9585),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/home': (context) => HomeScreen(isDarkMode: _isDarkMode, onThemeToggle: _toggleThemeMode,),
        '/profile': (context) => const ProfileScreen(),
        '/timetable': (context) => const TimeTableScreen(),
        '/marks': (context) => const MarksScreen(),
        '/datesheet': (context) => const DatesheetScreen(),
        '/mentor': (context) => const MentorCardScreen(),
        '/feedback': (context) => const FeedbackScreen(),
        '/docs': (context) => const AcademicDocumentsScreen(),

      },
    );
  }
}

