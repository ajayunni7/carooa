import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/routing/app_router.dart';
import 'package:caracess/shared/themes/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ProviderScope(child: CarAccessoriesApp()));
}

class CarAccessoriesApp extends ConsumerWidget {
  const CarAccessoriesApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

//salman
//devCreated
