import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:async';
import '../../auth/screens/auth_watcher.dart'; // Navigate here after splash

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate to AuthWatcher after 3 seconds
    Timer(const Duration(seconds: 3), () {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const AuthWatcher(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212), // Dark theme bg
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Z Logo with Glow
            Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.rectangle,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.cyan.withOpacity(0.5),
                        blurRadius: 40,
                        spreadRadius: 5,
                      ),
                      BoxShadow(
                        color: Colors.purple.withOpacity(0.3),
                        blurRadius: 60,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: Image.asset('assets/icon.jpg', fit: BoxFit.cover),
                  ),
                )
                .animate()
                .fade(duration: 800.ms)
                .scale(duration: 800.ms, curve: Curves.easeOutBack) // Pop in
                .then(delay: 500.ms) // Wait a bit
                .shimmer(
                  duration: 1500.ms,
                  color: Colors.white.withOpacity(0.3),
                ) // Shine effect
                .then(delay: 200.ms),

            const SizedBox(height: 30),

            // Text "ZILO"
            const Text(
                  'ZILO',
                  style: TextStyle(
                    fontFamily: 'Outfit', // Assuming we have this or default
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                )
                .animate()
                .fadeIn(delay: 500.ms, duration: 800.ms)
                .moveY(
                  begin: 20,
                  end: 0,
                  duration: 800.ms,
                  curve: Curves.easeOut,
                ),
          ],
        ),
      ),
    );
  }
}
