import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'models/screens/splash_screen.dart';
import 'models/screens/onboarding_screen.dart';
import 'models/screens/login_screen.dart';
import 'models/screens/register_screen.dart';
import 'models/screens/admin/admin_splash_screen.dart';
import 'models/screens/admin/admin_login_screen.dart';
import 'services/auth_service.dart';
import 'themes/app_theme.dart';
import 'utils/realme_13_viewport.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id', null);

  await _initializeFirebase();

  runApp(const DesaWisataApp());
}

Future<void> _initializeFirebase() async {
  try {
    await Firebase.initializeApp();
  } catch (e) {
    // Firebase is not configured for Android yet.
    // The app can still start, but Firebase-dependent features will not work.
    debugPrint('Firebase initialization failed: $e');
  }
}

class DesaWisataApp extends StatelessWidget {
  const DesaWisataApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AuthService())],
      child: Realme13Viewport(
        child: MaterialApp(
          title: 'DesaGo',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const SplashScreen(),
          routes: {
            '/onboarding': (context) => const OnboardingScreen(),
            '/login': (context) => const LoginScreen(),
            '/register': (context) => const RegisterScreen(),
            '/admin': (context) => const AdminSplashScreen(),
            '/admin/login': (context) => const AdminLoginScreen(),
          },
        ),
      ),
    );
  }
}
