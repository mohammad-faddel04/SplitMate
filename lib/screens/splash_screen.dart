// ignore_for_file: use_build_context_synchronously, prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // ✅ Added for AuthProvider
import '../widgets/background.dart';
import '../utils/page_transition.dart';
import 'intro_screen_1.dart';
import 'home_shell.dart'; // ✅ Added to navigate logged-in users

// ✅ BACKEND IMPORT
import '../../domain/providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _loadNext();
  }

  Future<void> _loadNext() async {
    // Keep the minimum delay for branding
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // ✅ LOGIC: Check if user is already logged in
    final authProvider = context.read<AuthProvider>();
    final bool isLoggedIn = authProvider.currentUser != null;

    final Widget nextScreen = isLoggedIn ? const HomeShell() : const IntroScreen1();

    try {
      Navigator.pushReplacement(
        context,
        ModernPageTransition(page: nextScreen),
      );
    } catch (e) {
      debugPrint("NAV ERROR >> $e");

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => nextScreen),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // SAFE fallback in case Background fails
      body: Background(
        safeMode: true, // ❤️ NEW — prevents white screen forever
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              SizedBox(height: 30),
              Image(
                image: AssetImage('assets/images/splitmate_logo.png'),
                width: 120,
              ),
              SizedBox(height: 16),
              Text(
                "SplitMate",
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0A8F8F),
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}