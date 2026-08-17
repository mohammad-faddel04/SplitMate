import 'package:flutter/material.dart';
import '../widgets/background.dart';
import '../widgets/header_brand_large.dart';
import '../widgets/progress_dots.dart';
import '../utils/page_transition.dart';
import 'intro_screen_2.dart';

class IntroScreen1 extends StatelessWidget {
  const IntroScreen1({super.key});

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

              // ⚪ WHITE CONTENT CARD
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: SingleChildScrollView(
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "What is SplitMate?",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0A4A6A),
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            "SplitMate is your ultimate companion for managing shared expenses with ease, clarity, and fairness.\n\n"
                            "Whether you're splitting rent with roommates, sharing costs on a trip with friends, organizing group gifts, or managing family budgets — SplitMate takes the stress out of who owes what.",
                            style: TextStyle(fontSize: 15, height: 1.4),
                          ),
                          SizedBox(height: 20),
                          Text(
                            "Why SplitMate?",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0A4A6A),
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            "• Custom shares — Not everyone pays the same?\n"
                            "• No problem.\n"
                            "• Debt simplification — Reduce messy paybacks.\n"
                            "• Clear summaries — Know exactly where money is going.\n"
                            "• Minimal interface — Fast, easy, enjoyable.",
                            style: TextStyle(fontSize: 15, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),
              const ProgressDots(currentIndex: 0),
              const SizedBox(height: 8),

              // NEXT BUTTON
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    ModernPageTransition(page: const IntroScreen2()),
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
