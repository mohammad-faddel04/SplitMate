// ignore_for_file: prefer_const_constructors, deprecated_member_use

import 'package:flutter/material.dart';
import '../../widgets/background.dart';
import '../../widgets/header_brand_large.dart';
import '../../widgets/back_button_round.dart';

class PrivacySecurityScreen extends StatelessWidget {
  const PrivacySecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      body: Background(
        child: SafeArea(
          child: Column(
            children: [
              /// ⭐ FIXED HEADER (same logic as Notifications screen)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: SizedBox(
                  height: 60,
                  child: Stack(
                    alignment: Alignment.center,
                    children: const [
                      Positioned(left: 0, child: BackButtonRound()),

                      Center(
                        child: SizedBox(width: 60, child: HeaderBrandLarge()),
                      ),

                      Positioned(right: 0, child: SizedBox(width: 45)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 10),

              /// TITLE
              const Text(
                "Privacy & Security",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0A4A6A),
                  decoration: TextDecoration.none,
                ),
              ),

              const SizedBox(height: 20),

              /// MAIN CONTENT
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 28, vertical: 10),
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.92),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Text(
                          """
SplitMate is committed to protecting your data and keeping your information secure.

WHAT WE PROTECT:
• Your personal details  
• Group and payment records  
• Local device storage  
• App communication data  

YOUR PRIVACY:
• We do not sell your information  
• We do not track your activity outside the app  
• Your data is only used to improve app functionality  

SECURITY TIPS:
• Use a strong, unique password  
• Avoid sharing your login details  
• Do not send sensitive information in groups  
• Always log out if using a shared device  
• Keep your app updated to the latest version  

If you have concerns, contact support anytime.
                          """,
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.55,
                            color: Colors.black87,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),

                      SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
