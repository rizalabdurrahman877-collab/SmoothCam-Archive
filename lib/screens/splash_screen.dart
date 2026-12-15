import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/app_background.dart';
import '../widgets/smooth_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _go();
  }

  Future<void> _go() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('splash_seen', true);
    } catch (_) {
      // Kegagalan penyimpanan preferensi tidak boleh menahan splash.
    }

    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SmoothLogo(size: 156),
                const SizedBox(height: 30),
                const Text(
                  'SmoothCam',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 37,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.8,
                    height: 1.05,
                    shadows: [Shadow(color: Color(0xFF3FE0FF), blurRadius: 24)],
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'ARCHIVE',
                  style: TextStyle(
                    color: Color(0xFF9BEAFF),
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 6,
                  ),
                ),
                const SizedBox(height: 17),
                Text(
                  'Simpan • Unduh • Nikmati',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .78),
                    fontSize: 14,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 34),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF247EFF), Color(0xFF7546E8)],
                    ),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white.withValues(alpha: .35)),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF3FE0FF).withValues(alpha: .32),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: const Text(
                    'VERSION 6.0',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                const SizedBox(height: 42),
                Text(
                  'YOUR CAMERA ARCHIVE, IN ONE PLACE',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .52),
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.7,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
