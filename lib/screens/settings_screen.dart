// ignore_for_file: prefer_const_constructors, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // ✅ Added for AuthProvider access
import '../widgets/background.dart';
import '../widgets/header_brand_large.dart';

// ✅ BACKEND IMPORT
import '../../domain/providers/auth_provider.dart';

// ✅ SCREEN IMPORTS
import '../screens/auth/login_screen.dart'; // Needed for direct navigation
import 'settings_pages/notifications_screen.dart';
import 'settings_pages/privacy_security_screen.dart';
import 'settings_pages/terms_screen.dart';
import 'settings_pages/support_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // ================================================================
  // LOGOUT POPUP
  // ================================================================
  void showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Log Out"),
        content: Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
            child: Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: Text("Log Out", style: TextStyle(color: Colors.red)),
            onPressed: () async {
              // ✅ LOGIC: Trigger actual Cloud Sign Out
              await context.read<AuthProvider>().logout();
              
              if (context.mounted) {
                // ✅ FIX: Use direct navigation instead of named route to avoid crash
                Navigator.pushAndRemoveUntil(
                  context, 
                  MaterialPageRoute(builder: (_) => const LoginScreen()), 
                  (route) => false
                );
              }
            },
          ),
        ],
      ),
    );
  }

  // ================================================================
  // OPTION BUILDER (Friend's UI Design)
  // ================================================================
  Widget buildOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 28, vertical: 10),
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
        child: Row(
          children: [
            Icon(icon, size: 28, color: Color(0xFF0A4A6A)),
            SizedBox(width: 18),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0A4A6A),
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 18, color: Color(0xFF0A4A6A)),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // BUILD
  // ================================================================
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
              SizedBox(height: 15),

              /// ⭐ CLEAN HEADER (LOGO ONLY — NO TITLE)
              Center(
                child: SizedBox(
                  height: 60,
                  width: 60,
                  child: HeaderBrandLarge(), // Only logo
                ),
              ),

              SizedBox(height: 25),

              /// ⭐ SETTINGS OPTIONS LIST
              Expanded(
                child: ListView(
                  padding: EdgeInsets.only(top: 0),
                  children: [
                    buildOption(
                      icon: Icons.notifications,
                      title: "Notifications",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NotificationsScreen(),
                          ),
                        );
                      },
                    ),

                    buildOption(
                      icon: Icons.security,
                      title: "Privacy & Security",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PrivacySecurityScreen(),
                          ),
                        );
                      },
                    ),

                    buildOption(
                      icon: Icons.description,
                      title: "Terms & Conditions",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TermsScreen(),
                          ),
                        );
                      },
                    ),

                    buildOption(
                      icon: Icons.support_agent,
                      title: "Support",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SupportScreen(),
                          ),
                        );
                      },
                    ),

                    buildOption(
                      icon: Icons.logout,
                      title: "Log Out",
                      onTap: () => showLogoutDialog(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}