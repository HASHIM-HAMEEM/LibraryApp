import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart'; // Temporarily disabled

import 'providers/auth_provider.dart' as auth_provider;
import 'providers/user_provider.dart';
import 'providers/subscription_provider.dart';
import 'providers/visit_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/reset_password_screen.dart';
import 'utils/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'firebase_options.dart' show firebaseOptions;
// import 'services/auth_state_listener.dart'; // Disabled for temporary auth

// final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
//     FlutterLocalNotificationsPlugin(); // Temporarily disabled

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase first (handle duplicate app error)
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: firebaseOptions,
      );
    }
  } catch (e) {
    // Firebase might already be initialized, continue anyway
    print('Firebase already initialized: $e');
  }

  // Initialize Hive before creating providers
  await _initializeServices();

  // Run the app after services are initialized
  runApp(const LibraryApp());
}

Future<void> _initializeServices() async {
  try {
    await Hive.initFlutter();
    await Hive.openBox('userBox');
    await Hive.openBox('settingsBox');
    print('Hive boxes initialized successfully');
  } catch (e) {
    print('Error initializing Hive: $e');
  }
  // Firebase is already initialized in main()
}

class LibraryApp extends StatelessWidget {
  const LibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => auth_provider.AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
        ChangeNotifierProvider(create: (_) => VisitProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          // Auth state listener disabled - using temporary auth provider
          // WidgetsBinding.instance.addPostFrameCallback((_) {
          //   AuthStateListener.startListening(context);
          // });
          
          return MaterialApp(
            title: 'Library App',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            home: StreamBuilder<firebase_auth.User?> (
              stream: firebase_auth.FirebaseAuth.instance.authStateChanges(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SplashScreen();
                }
                
                if (snapshot.hasData) {
                  // User is signed in, check their profile status
                  return const DashboardScreen();
                } else {
                  // User is not signed in
                  return const LoginScreen();
                }
              },
            ),
            routes: {
              '/login': (context) => const LoginScreen(),
              '/forgot-password': (context) => const ForgotPasswordScreen(),
              '/reset-password': (context) => const ResetPasswordScreen(),
            },
          );
        },
      ),
    );
  }
}
