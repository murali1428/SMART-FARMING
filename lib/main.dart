import 'package:farmer_signal/Login%20Section/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // ── Open all Hive boxes before runApp ──────────────────────────────────────
  await Hive.openBox('authBox');     // login session / tokens
  await Hive.openBox('userBox');     // officer id (key: 'id') saved at login
  await Hive.openBox('locationBox'); // lat/lng (keys: 'latitude','longitude') saved at login
  await Hive.openBox('deviceBox');   // device id (key: 'device_id') saved at login
  // ──────────────────────────────────────────────────────────────────────────

  final savedThemeMode = await AdaptiveTheme.getThemeMode();
  runApp(MyApp(savedThemeMode: savedThemeMode));
}

class MyApp extends StatelessWidget {
  final AdaptiveThemeMode? savedThemeMode;

  const MyApp({super.key, this.savedThemeMode});

  @override
  Widget build(BuildContext context) {
    return AdaptiveTheme(
      light: AppTheme.light,
      dark: AppTheme.dark,
      initial: savedThemeMode ?? AdaptiveThemeMode.light,
      builder: (theme, darkTheme) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Farm Signal',
        theme: theme,
        darkTheme: darkTheme,
        home: const SplashScreen(),
      ),
    );
  }
}