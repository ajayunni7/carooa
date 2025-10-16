import 'dart:io' show Platform;
import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/routing/app_router.dart';
import 'package:caracess/shared/themes/app_theme.dart';
import 'package:caracess/shared/interceptors/auth_interceptor.dart';
import 'package:caracess/shared/services/api_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// Background handler for FCM (required for terminated/background delivery)
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('📩 BG message: ${message.messageId}');
  print('📩 BG data: ${message.data}');
}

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

  // Register background handler BEFORE any other messaging usage
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Requesting permission for notifications
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  // Ensure FCM auto-init is enabled so token will be created when possible
  await messaging.setAutoInitEnabled(true);
  // iOS: Present notifications while app is in foreground
  await messaging.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );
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

  // Print FCM token to terminal when available, with retries on iOS
  try {
    // Always listen for token refresh/availability
    FirebaseMessaging.instance.onTokenRefresh.listen((token) {
      print('🔄 FCM token refreshed/available: $token');
    });

    // Try immediate fetch first (guarded for iOS APNs readiness)
    String? token;
    if (Platform.isIOS) {
      final apns = await FirebaseMessaging.instance.getAPNSToken();
      if (apns != null) {
        token = await FirebaseMessaging.instance.getToken();
      }
    } else {
      token = await FirebaseMessaging.instance.getToken();
    }
    if (token != null && token.isNotEmpty) {
      print('✅ FCM Token: $token');
    } else {
      // Retry a few times to wait for token readiness
      for (int i = 1; i <= 12; i++) {
        if (Platform.isIOS) {
          // On iOS, check APNs readiness as a hint
          final apns = await FirebaseMessaging.instance.getAPNSToken();
          if (apns == null) {
            await Future.delayed(const Duration(seconds: 5));
          }
        } else {
          await Future.delayed(const Duration(seconds: 5));
        }
        token = await FirebaseMessaging.instance.getToken();
        if (token != null && token.isNotEmpty) {
          print('✅ FCM Token (delayed): $token');
          break;
        }
        if (i == 12) {
          print(
            '⚠️ FCM token not available yet. It will print via onTokenRefresh when ready.',
          );
        }
      }
    }
  } catch (e, s) {
    print('❌ Failed to obtain FCM token: $e');
    print(s);
  }

  // Foreground and tap handlers
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('📨 FG message from: ${message.from}');
    print('📨 FG data: ${message.data}');
    if (message.notification != null) {
      print(
        '📨 FG notification: ${message.notification!.title} | ${message.notification!.body}',
      );
    }
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print('🟣 Notification tapped. Data: ${message.data}');
  });
  // Setup providers
  final container = ProviderContainer();

  runApp(ProviderScope(parent: container, child: const CarAccessoriesApp()));
}

class CarAccessoriesApp extends ConsumerWidget {
  const CarAccessoriesApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Auth interceptor is already set up in ApiService constructor

    final apiService = ref.watch(apiServiceProvider);
    AuthInterceptor.setupAuthInterceptor(apiService.dio, ref);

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
// bugfix/checkout backup branch
//profile
//beforereviewfix
//notifinal
//
//
//shippingaddress-backup
