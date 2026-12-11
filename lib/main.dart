import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/auth_gate.dart';
import 'services/settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase-ті firebase_options.dart конфигурациясымен іске қосу
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Жергілікті жадтан сақталған тақырыпты (ашық/қараңғы) оқу
  final isDark = await SettingsService().loadDarkMode();
  SettingsService.themeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;

  runApp(const QarjyApp());
}

class QarjyApp extends StatelessWidget {
  const QarjyApp({super.key});

  static const Color seedColor = Color(0xFF1B8A5A); // Qarjy жасыл түсі

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: SettingsService.themeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'Qarjy',
          debugShowCheckedModeBanner: false,
          themeMode: mode,
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: seedColor,
            brightness: Brightness.light,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: seedColor,
            brightness: Brightness.dark,
          ),
          home: const AuthGate(),
        );
      },
    );
  }
}
