import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/routing/app_router.dart';
import 'package:caracess/shared/themes/app_theme.dart';
import 'package:caracess/shared/services/api_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Add global error handling to prevent crashes
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    print('🚨 Flutter Error: ${details.exception}');
    print('🚨 Stack trace: ${details.stack}');
  };

  // Handle platform errors
  // PlatformDispatcher.instance.onError = (error, stack) {
  //   print('🚨 Platform Error: $error');
  //   print('🚨 Stack trace: $stack');
  //   return true;
  // };

  await Firebase.initializeApp();

  // Requesting permission for notifications
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    announcement: false,
    badge: true,
    carPlay: false,
    criticalAlert: false,
    provisional: false,
    sound: true,
  );

  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    print('User granted permission');
  } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
    print('User granted provisional permission');
  } else {
    print('User declined or has not accepted permission');
  }

  final fcmToken = await FirebaseMessaging.instance.getToken();
  print("FCM Token: $fcmToken");
  // Setup auth interceptor after app initialization
  final container = ProviderContainer();
  final apiService = container.read(apiServiceProvider);
  // Note: We'll setup the interceptor when we have a WidgetRef context

  runApp(ProviderScope(parent: container, child: const CarAccessoriesApp()));
}

class CarAccessoriesApp extends ConsumerWidget {
  const CarAccessoriesApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Setup auth interceptor after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        ref.read(apiServiceProvider).setupAuthInterceptor(ref);
      } catch (e) {
        print('🚨 Failed to setup auth interceptor: $e');
      }
    });

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: ref.watch(routerProvider),
      scaffoldMessengerKey: scaffoldMessengerKey, // ✅ Attach global key here
      builder: (context, child) {
        // Initialize SizeConfig here where we have access to MediaQuery
        SizeConfig.init(context);
        return child!;
      },
    );
  }
}

//cdw copy
// working apis
