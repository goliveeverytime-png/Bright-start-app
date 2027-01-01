import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/app_provider.dart';
import 'screens/splash_screen.dart';

const navy = Color(0xFF0A0E2E);
const purple = Color(0xFF4A2C82);
const gold = Color(0xFFE8D5A3);

// Firebase future production structure:
// Firestore: users/{uid}, boards/{boardId}, classes/{classId},
// subjects/{subjectId}, chapters/{chapterId}, materials/{materialId},
// tests/{testId}, results/{resultId}.
// Storage: materials/pdfs/{classId}/{subjectId}/... and
// materials/videos/{classId}/{subjectId}/...
// Auth: FirebaseAuth.instance.verifyPhoneNumber(...) for real phone OTP.
// Demo OTP remains available until Firebase configuration is supplied.

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try { await Firebase.initializeApp(); } catch(e) { print("Firebase error: $e"); }
  final provider = AppProvider();
  await provider.loadSaved();
  runApp(ChangeNotifierProvider.value(value: provider, child: const BrightStarApp()));
}

class BrightStarApp extends StatelessWidget {
  const BrightStarApp({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final base = ThemeData(
      brightness: app.isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: app.isDark ? navy : const Color(0xFFF4F2FA),
      colorScheme: ColorScheme.fromSeed(seedColor: purple, brightness: app.isDark ? Brightness.dark : Brightness.light, primary: purple, secondary: gold),
      useMaterial3: true,
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bright Star',
      theme: base.copyWith(textTheme: GoogleFonts.poppinsTextTheme(base.textTheme)),
      home: const SplashScreen(),
    );
  }
}

class StarGradient extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius radius;
  const StarGradient({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.radius = const BorderRadius.all(Radius.circular(22))});
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(borderRadius: radius, gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [navy, purple]), boxShadow: [BoxShadow(color: purple.withOpacity(.18), blurRadius: 18, offset: const Offset(0, 8))]),
    child: child,
  );
}
