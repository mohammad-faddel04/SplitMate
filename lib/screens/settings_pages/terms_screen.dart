// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../widgets/background.dart';
import '../../widgets/header_brand_large.dart';
import '../../widgets/back_button_round.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Background(
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 10),

              /// ⭐ FIXED TOP HEADER (proper back button + centered logo)
              const SizedBox(
                height: 60,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    /// LEFT BACK BUTTON (reusable widget)
                    Positioned(left: 20, child: BackButtonRound()),

                    /// ⭐ CENTER LOGO ONLY (no SplitMate text to avoid overflow)
                    Center(
                      child: SizedBox(
                        width: 60,
                        child: HeaderBrandLarge(
                          centered: true,
                          showName: false,
                        ),
                      ),
                    ),

                    /// RIGHT SPACER for symmetry
                    Positioned(right: 20, child: SizedBox(width: 45)),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// TITLE
              const Text(
                "Terms & Conditions",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0A4A6A),
                ),
              ),

              const SizedBox(height: 20),

              /// MAIN CONTENT
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.93),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Text(
                          "Welcome to SplitMate!\n\n"
                          "These Terms & Conditions explain how you may use the SplitMate mobile application. "
                          "By using SplitMate, you agree to the following:\n\n"
                          "1. User Responsibility\n"
                          "   You are responsible for the accuracy of the expenses and information you add to the app.\n\n"
                          "2. Data Usage\n"
                          "   SplitMate stores basic user and group data only to provide app functionality.\n\n"
                          "3. Privacy\n"
                          "   We do not share your information with external parties. All data stays private.\n\n"
                          "4. Payments\n"
                          "   SplitMate does NOT process real payments; saved cards are only placeholders.\n\n"
                          "5. Limitations\n"
                          "   • Do not misuse the app\n"
                          "   • Do not attempt to hack or reverse-engineer the application\n\n"
                          "6. Liability\n"
                          "   SplitMate is not responsible for errors caused by incorrect user inputs.\n\n"
                          "7. Updates\n"
                          "   Continuing to use the app means you accept any updated terms.\n\n"
                          "If you have questions, contact us through the Support page.",
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.55,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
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
