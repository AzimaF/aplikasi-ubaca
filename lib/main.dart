import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'screens/auth/login_screen.dart';
import 'screens/main_navigation.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (DefaultFirebaseOptions.isConfigured) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      if (kIsWeb) {
        await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
      } else {
        FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
        await notificationService.init();
      }
    } catch (e) {
      debugPrint('Firebase init warning: $e');
    }
  }
  runApp(const UbacaApp());
}

class UbacaApp extends StatelessWidget {
  const UbacaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ubaca',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF8C00),
          primary: const Color(0xFFFF8C00),
          surface: const Color(0xFFF8F9FE),
        ),
        textTheme: GoogleFonts.nunitoTextTheme(Theme.of(context).textTheme),
        useMaterial3: true,
      ),
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        final clampedScaler = mediaQuery.textScaler.clamp(
          minScaleFactor: 0.9,
          maxScaleFactor: 1.15,
        );
        final isWide = mediaQuery.size.width > 640;

        return MediaQuery(
          data: mediaQuery.copyWith(textScaler: clampedScaler),
          child: isWide
              ? Container(
                  color: const Color(0xFFEDEFF5),
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: child ?? const SizedBox.shrink(),
                  ),
                )
              : (child ?? const SizedBox.shrink()),
        );
      },
      home: const _AuthGate(),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    if (!DefaultFirebaseOptions.isConfigured) {
      return const LoginScreen();
    }

    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFFF8F9FE),
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFFFF8C00)),
            ),
          );
        }

        final user = snapshot.data;
        if (user != null) {
          return FutureBuilder<void>(
            future: authService.loadUserProfile(user),
            builder: (context, profileSnap) {
              if (profileSnap.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  backgroundColor: Color(0xFFF8F9FE),
                  body: Center(
                    child: CircularProgressIndicator(color: Color(0xFFFF8C00)),
                  ),
                );
              }
              return const MainNavigation();
            },
          );
        }

        return const LoginScreen();
      },
    );
  }
}
