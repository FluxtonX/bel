import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'package:bel_interface/views/auth/splash_screen.dart';
import 'package:bel_interface/controllers/notifications/notification_service.dart';
import 'package:bel_interface/controllers/notifications/alarm_service.dart';
import 'package:bel_interface/controllers/notifications/zone_monitor_service.dart';

/// Top-level background message handler for FCM
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // If you're going to use other Firebase services in the background, such as Firestore,
  // make sure you call `initializeApp` before using other Firebase services.
  debugPrint("Handling a background message: ${message.messageId}");
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bool firebaseInitialized = false;
  try {
    debugPrint("🚀 Starting Firebase initialization...");
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      debugPrint("✅ Firebase initialized successfully (New)");
    } else {
      debugPrint("✅ Firebase already initialized");
    }
    firebaseInitialized = true;

    // Register background messaging handler
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Initialize Notification & Alarm Services
    await NotificationService.initialize();
    await AlarmService.initialize();
    debugPrint("✅ Services initialized successfully");

    // Start zone monitoring when user is logged in
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        ZoneMonitorService.startMonitoring();
        debugPrint("🔍 Zone monitoring started for ${user.uid}");
      } else {
        ZoneMonitorService.stopMonitoring();
        debugPrint("🛑 Zone monitoring stopped (user logged out)");
      }
    });
  } catch (e) {
    debugPrint("❌ Initialization failed: $e");
  }

  runApp(MyApp(isFirebaseInitialized: firebaseInitialized));
}

class MyApp extends StatelessWidget {
  final bool isFirebaseInitialized;
  const MyApp({super.key, required this.isFirebaseInitialized});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BEL Interface',
      theme: ThemeData(brightness: Brightness.dark, primarySwatch: Colors.teal),
      home: isFirebaseInitialized
          ? const SplashScreen()
          : Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 64,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Firebase Initialization Failed',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Please ensure you have a stable internet connection and the app is configured correctly.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () {
                          // This would ideally retry, but for now simple restart hint
                          debugPrint("Restart app to retry initialization");
                        },
                        child: const Text('RETRY'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
