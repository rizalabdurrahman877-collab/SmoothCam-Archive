import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/settings_provider.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/update_screen.dart';
import 'screens/settings_screen.dart';

class SmoothCamArchiveApp extends StatelessWidget {
  const SmoothCamArchiveApp({super.key});

  ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    const accent = Color(0xFF69DFFF);
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF397BFF),
      brightness: brightness,
      surface: dark ? const Color(0xFF101B3B) : const Color(0xFFF1F6FF),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme.copyWith(secondary: accent),
      scaffoldBackgroundColor:
          dark ? const Color(0xFF08132F) : const Color(0xFF10265A),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: dark ? const Color(0x261FFFFFFF) : const Color(0x30FFFFFF),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0x38FFFFFF)),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0x26FFFFFF),
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark ? const Color(0xFF17264D) : const Color(0xFF17366D),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return MaterialApp(
      title: 'SmoothCam Archive',
      debugShowCheckedModeBanner: false,
      themeMode: settings.themeMode,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/home': (_) => const HomeScreen(),
        '/update': (_) => const UpdateScreen(),
        '/settings': (_) => const SettingsScreen(),
      },
    );
  }
}
