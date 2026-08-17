// ignore_for_file: prefer_const_constructors, deprecated_member_use

import 'package:flutter/material.dart';
import '../../widgets/background.dart';
import '../../widgets/header_brand_large.dart';
import '../../widgets/back_button_round.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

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
              const SizedBox(height: 10),

              /// ⭐ FIXED TOP HEADER (Back button + centered logo)
              SizedBox(
                height: 60,
                child: Stack(
                  alignment: Alignment.center,
                  children: const [
                    /// LEFT BACK BUTTON
                    Positioned(left: 20, child: BackButtonRound()),

                    /// ⭐ CENTER LOGO ONLY (NO TEXT → no overflow)
                    Center(
                      child: SizedBox(
                        width: 60,
                        child: HeaderBrandLarge(
                          centered: true,
                          showName: false, // 🚀 FIXED
                        ),
                      ),
                    ),

                    /// RIGHT SPACER to balance layout
                    Positioned(right: 20, child: SizedBox(width: 45)),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              /// PAGE TITLE
              const Text(
                "Support",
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
                  padding: EdgeInsets.symmetric(horizontal: 28, vertical: 10),
                  child: Column(
                    children: [
                      /// EMAIL SECTION
                      supportCard(
                        icon: Icons.email_outlined,
                        title: "Email Support",
                        subtitle: "splitmate.support@gmail.com",
                      ),

                      /// PHONE SECTION
                      supportCard(
                        icon: Icons.phone_in_talk,
                        title: "Phone Support",
                        subtitle: "+962 7X XXX XXXX",
                      ),

                      /// SEND MESSAGE BUTTON
                      GestureDetector(
                        onTap: () {},
                        child: Container(
                          margin: EdgeInsets.only(top: 14),
                          padding: EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: Color(0xFF0A4A6A),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Center(
                            child: Text(
                              "Send us a message",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      /// INFORMATION BOX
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
                        child: const Text(
                          """
For faster support, please include:

• Your full name  
• Your registered email  
• A clear description of the issue  
• Screenshots if possible  

We usually respond within 24 hours.
                          """,
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.55,
                            color: Colors.black87,
                            decoration: TextDecoration.none,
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

  /// REUSABLE SUPPORT CARD
  Widget supportCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      margin: EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 26, color: Color(0xFF0A4A6A)),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              "$title\n$subtitle",
              style: TextStyle(
                fontSize: 16,
                height: 1.45,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0A4A6A),
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
