import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hunarlink/firebase_options.dart';
import 'package:hunarlink/core/router/app_router.dart';
import 'package:hunarlink/core/theme/app_theme.dart';
import 'package:firebase_app_check/firebase_app_check.dart';



void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase init
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // App Check disable karo debug mode mein
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.debug,
  );
  // Hive init
  await Hive.initFlutter();

  runApp(
    const ProviderScope(  // Riverpod ka root wrapper
      child: HunarLinkApp(),
    ),
  );
}

class HunarLinkApp extends ConsumerWidget {
  const HunarLinkApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'HunarLink',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}