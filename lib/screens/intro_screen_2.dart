// ignore_for_file: deprecated_member_use, prefer_const_constructors

import 'package:flutter/material.dart';
import '../widgets/background.dart';
import '../widgets/header_brand_large.dart';
import '../widgets/progress_dots.dart';
import '../utils/page_transition.dart';
import 'auth/terms_consent_screen.dart';

class IntroScreen2 extends StatelessWidget {
  const IntroScreen2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: Background(
        child: SafeArea(
          child: Column(
            children: [
              const HeaderBrandLarge(centered: true),
              const SizedBox(height: 20),

              // WHITE CARD
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.92),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: SingleChildScrollView(
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "What Makes Us Different?",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0A4A6A),
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            "SplitMate solves real-life group expense issues by simplifying payments, clarifying who owes what, and automating settlements.\n\n"
                            "No messy spreadsheets, no awkward conversations — just fair, clear expense sharing.",
                            style: TextStyle(fontSize: 15, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),
              const ProgressDots(currentIndex: 1),
              const SizedBox(height: 8),

              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    ModernPageTransition(page: const TermsConsentScreen()),
                  );
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A4A6A),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    "Next →",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
