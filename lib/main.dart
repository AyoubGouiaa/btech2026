import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme.dart';
import 'screens/splash_screen.dart';
import 'screens/landing_screen.dart';
import 'screens/main_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const SenseApp());
}

class SenseApp extends StatelessWidget {
  const SenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SENSE — Neuro-Emotion Monitoring',
      debugShowCheckedModeBanner: false,
      theme: SenseTheme.build(),
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/landing': (_) => const LandingScreen(),
        '/dashboard': (_) => const MainShell(),
      },
      // Fallback for unknown routes
      onUnknownRoute: (settings) => MaterialPageRoute(
        builder: (_) => const LandingScreen(),
      ),
    );
  }
}
