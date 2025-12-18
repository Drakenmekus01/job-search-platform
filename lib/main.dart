// File: main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Local imports
import 'theme_manager.dart';
import 'auth/landing_page.dart';
import 'auth/login.dart';
import 'auth/register.dart';

// Worker
import 'worker/dashboard.dart';
import 'worker/profile_view.dart';
import 'worker/subscribers.dart';
import 'worker/manage_services.dart';

// Client
import 'client/dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    ChangeNotifierProvider(create: (_) => ThemeManager(), child: const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeManager = Provider.of<ThemeManager>(context);

    return MaterialApp(
      title: 'Informal Job & Skill Matching',
      debugShowCheckedModeBanner: false,

      themeMode: themeManager.isDarkMode ? ThemeMode.dark : ThemeMode.light,

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),

      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),

      // ✅ Launch landing page first
      home: const LandingPage(),

      // Unified route names
      routes: {
        '/landing': (_) => const LandingPage(),
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),

        // Worker section
        '/worker/dashboard': (_) => const WorkerDashboard(),
        '/worker/profile': (_) => const WorkerProfileView(),
        '/worker/subscribers': (_) => const SubscribersPage(),
        '/worker/manage-services': (_) => const ManageServicesPage(),

        // Client section
        '/client/dashboard': (_) => const ClientDashboard(),
      },
    );
  }
}
