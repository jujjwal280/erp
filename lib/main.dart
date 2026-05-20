import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';
import 'core/app_theme.dart';
import 'providers/user_provider.dart';
import 'ui/splash.dart';
import 'auth/login.dart';
import 'auth/signup.dart';
import 'auth/verify_email.dart';
import 'screens/home.dart';
import 'screens/drawer/attendance.dart';
import 'screens/drawer/marks.dart';
import 'screens/drawer/profile.dart';
import 'screens/drawer/mentor_card.dart';
import 'screens/drawer/notification.dart';
import 'screens/drawer/time_table.dart';
import 'screens/drawer/datesheet.dart';
import 'screens/drawer/feedback.dart';
import 'screens/drawer/academic_document.dart';
import 'screens/faculty/faculty_home.dart';
import 'screens/admin/admin_screen.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Enable offline persistence
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  // FCM background handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(isDarkModeProvider);

    return MaterialApp(
      title: 'UniERP',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      initialRoute: '/',
      routes: {
        '/':              (_) => const SplashScreen(),
        '/login':         (_) => const LoginScreen(),
        '/signup':        (_) => const SignupScreen(),
        '/verify-email':  (_) => const VerifyEmailScreen(),
        '/home':          (_) => const HomeScreen(),
        //'/faculty-home':  (_) => const FacultyHomeScreen(),
        //'/admin':         (_) => const AdminScreen(),
        '/attendance':    (_) => const AttendanceScreen(course: '', section: '', branch: '', semester: '', studentId: '',),
        '/marks':         (_) => const MarksScreen(),
        '/timetable':     (_) => const TimeTableScreen(),
        '/datesheet':     (_) => const DatesheetScreen(),
        '/profile':       (_) => const ProfileScreen(),
        '/mentor':        (_) => const MentorCardScreen(),
        '/notifications': (_) => const NotificationScreen(),
        '/feedback':      (_) => const FeedbackScreen(),
        '/docs':          (_) => const AcademicDocumentsScreen(),
      },
    );
  }
}