import 'package:flutter/material.dart';
import '../../widgets/background.dart';
import '../../widgets/header_brand_large.dart';
import '../../utils/page_transition.dart';
import 'login_screen.dart';

class TermsConsentScreen extends StatefulWidget {
  const TermsConsentScreen({super.key});

  @override
  State<TermsConsentScreen> createState() => _TermsConsentScreenState();
}

class _TermsConsentScreenState extends State<TermsConsentScreen> {
  bool privacy = false;
  bool terms = false;
  bool news = false;

  bool get canContinue => privacy && terms;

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
                      color: Colors.white.withValues(alpha: .92),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        CheckboxListTile(
                          title: const Text("I agree to the Privacy Policy"),
                          value: privacy,
                          onChanged: (v) => setState(() => privacy = v!),
                        ),
                        CheckboxListTile(
                          title: const Text("I agree to the Terms of Service"),
                          value: terms,
                          onChanged: (v) => setState(() => terms = v!),
                        ),
                        CheckboxListTile(
                          title: const Text(
                              "Subscribe to SplitMate news and tips (optional)"),
                          value: news,
                          onChanged: (v) => setState(() => news = v!),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // NEXT BUTTON (disabled unless both are checked)
              GestureDetector(
                onTap: canContinue
                    ? () {
                        Navigator.push(
                          context,
                          ModernPageTransition(page: const LoginScreen()),
                        );
                      }
                    : null,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: canContinue
                        ? const Color(0xFF0A4A6A)
                        : Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    "Next →",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: canContinue ? Colors.white : Colors.white70,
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
