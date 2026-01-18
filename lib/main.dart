import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:turf_time/providers/auth_provider.dart';
import 'package:turf_time/firebase_options.dart';
import 'theme.dart';
import 'nav.dart';
import 'package:turf_time/config/app_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    // Check if Firebase is already initialized
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      debugPrint('Firebase initialized successfully.');
    } else {
      debugPrint('Firebase already initialized.');
    }
    AppConfig.firebaseReady = true;
  } catch (e) {
    // If we get a duplicate-app error, Firebase is already initialized
    if (e.toString().contains('duplicate-app')) {
      debugPrint('Firebase already initialized (caught duplicate-app error).');
      AppConfig.firebaseReady = true;
    } else {
      AppConfig.firebaseReady = false;
      debugPrint('Firebase initialization failed. Error: $e');
    }
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp.router(
        title: 'TurfTime',
        debugShowCheckedModeBanner: false,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: ThemeMode.system,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
