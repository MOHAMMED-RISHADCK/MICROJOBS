import 'dart:async';
import 'package:flutter/material.dart';
import 'package:microjobs/dashboard.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:microjobs/login.dart';
// ✅ make sure you have this file & ModernHomePage widget

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late Animation<double> _scaleAnimation;
  late AnimationController _textController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // 🎬 Start animations
    _logoController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _scaleAnimation =
        CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack);
    _logoController.forward();

    _textController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _fadeAnimation =
        CurvedAnimation(parent: _textController, curve: Curves.easeIn);
    Future.delayed(const Duration(milliseconds: 800), () {
      _textController.forward();
    });

    // 🔍 Check login status after splash delay
    checkLoginStatus();
  }

  /// ✅ Check login state
  Future<void> checkLoginStatus() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    bool loggedIn = pref.getBool('logged_in') ?? false;

    // Wait for animation/splash
    await Future.delayed(const Duration(seconds: 4));

    if (!mounted) return; // Prevents setState/navigation after dispose

    if (loggedIn) {
      // ✅ Navigate to home page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ModernHomePage(
            
          ),
        ),
      );
    } else {
      // 🔑 Navigate to login page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPg()),
      );
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 🏙️ Background
          Image.network(
            "https://i.pinimg.com/736x/45/a4/32/45a4321c5007bf9147dfea0a1b06309f.jpg",
            fit: BoxFit.cover,
          ),

          // 🌈 Gradient overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.6),
                  const Color(0xFF4A148C).withOpacity(0.7),
                  const Color(0xFFE91E63).withOpacity(0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // 🌟 Logo & Text
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withOpacity(0.25),
                      Colors.transparent,
                    ],
                    radius: 0.8,
                  ),
                ),
              ),
              ScaleTransition(
                scale: _scaleAnimation,
                child: Image.network(
                  "https://cdn-icons-png.flaticon.com/512/7556/7556944.png",
                  height: 120,
                ),
              ),
              const SizedBox(height: 25),
              FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: const [
                    Text(
                      "MICROJOBS",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Find work. Hire talent. Grow together.",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 50),
              FadeTransition(
                opacity: _fadeAnimation,
                child: const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
