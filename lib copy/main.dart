import 'package:flutter/material.dart';

import 'auth_state.dart';
import 'routes/app_router.dart';

class AppColors {
  static const Color primary = Colors.deepPurple;
  static const Color secondary = Colors.orangeAccent;
  static const Color backgroundLight = Color(0xFFF5F5F5);
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surfaceLight = Colors.white;
  static const Color surfaceDark = Color(0xFF1E1E1E);
}

class AppGlobalContext extends InheritedWidget {
  final String nameGlobal;
  final String emailGlobal;

  const AppGlobalContext({
    super.key,
    required this.nameGlobal,
    required this.emailGlobal,
    required super.child,
  });

  static AppGlobalContext? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppGlobalContext>();
  }

  @override
  bool updateShouldNotify(AppGlobalContext oldWidget) {
    return oldWidget.emailGlobal != emailGlobal || oldWidget.nameGlobal != nameGlobal;
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyAppWrapper());
}

class MyAppWrapper extends StatelessWidget {
  const MyAppWrapper({super.key});

  @overridej
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: authNotifier,
      builder: (context, child) {
        return AppGlobalContext(
          nameGlobal: authNotifier.name,
          emailGlobal: authNotifier.email,
          child: const MyApp(),
        );
      },
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'App Refatorado',
      themeMode: ThemeMode.system,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.backgroundLight,
        cardColor: AppColors.surfaceLight,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          secondary: AppColors.secondary,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        scaffoldBackgroundColor: AppColors.backgroundDark,
        cardColor: AppColors.surfaceDark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          secondary: AppColors.secondary,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.backgroundDark,
          foregroundColor: Colors.white,
        ),
      ),
      routerConfig: router,
    );
  }
}