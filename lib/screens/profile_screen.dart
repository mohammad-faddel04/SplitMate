// ignore_for_file: prefer_const_constructors, deprecated_member_use, prefer_const_literals_to_create_immutables

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../widgets/universal_avatar.dart';

import '../widgets/background.dart';
import '../widgets/header_brand_large.dart';

// ✅ BACKEND IMPORTS
import '../../domain/providers/auth_provider.dart';

// IMPORT PROFILE SCREENS
import 'profile_screens/change_picture_screen.dart';
import 'profile_screens/change_email_screen.dart';
import 'profile_screens/change_password_screen.dart';
import 'profile_screens/change_name_screen.dart';
import 'profile_screens/saved_cards_screen.dart';
import 'profile_screens/delete_account_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Logic Note: Data is now handled by AuthProvider for real-time cloud sync

  @override
  void initState() {
    super.initState();
    // No manual loadUserData needed as we use context.watch
  }

  /// Refresh screen after any edit action
  Future navigateAndRefresh(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    // AuthProvider will notify listeners automatically upon data change
  }

  // OPTION BUILDER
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

  @override
  Widget build(BuildContext context) {
    // ✅ LOGIC: Connect to Cloud User Data
    final user = context.watch<AuthProvider>().currentUser;
    final userName = user?.name ?? "User";
    final userEmail = user?.email ?? "user@example.com";
    final profilePic = user?.profilePictureUrl;

    return Background(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 20),

            /// ⭐ FIXED HEADER — no showName, centered logo only
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [HeaderBrandLarge(centered: true)],
            ),

            SizedBox(height: 14),

            /// ------------------------------------
            /// PROFILE HEADER BOX
            /// ------------------------------------
            Container(
              margin: EdgeInsets.symmetric(horizontal: 28),
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => navigateAndRefresh(ChangePictureScreen()),
                    child: UniversalAvatar(
                      radius: 32,
                      imageUrl: profilePic,
                      name: userName,
                      fileImage: (profilePic != null && !profilePic.startsWith('http')) ? File(profilePic) : null,
                    ),
                  ),
                  SizedBox(width: 16),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: TextStyle(
                          fontSize: 18,
                          color: Color(0xFF0A4A6A),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        userEmail,
                        style: TextStyle(fontSize: 14, color: Colors.black54),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 15),

            /// ------------------------------------
            /// OPTIONS LIST
            /// ------------------------------------
            Expanded(
              child: ListView(
                children: [
                  buildOption(
                    icon: Icons.person,
                    title: "Change Name",
                    onTap: () => navigateAndRefresh(ChangeNameScreen()),
                  ),
                  buildOption(
                    icon: Icons.camera_alt,
                    title: "Change Picture",
                    onTap: () => navigateAndRefresh(ChangePictureScreen()),
                  ),
                  buildOption(
                    icon: Icons.email,
                    title: "Change Email",
                    onTap: () => navigateAndRefresh(ChangeEmailScreen()),
                  ),
                  buildOption(
                    icon: Icons.lock,
                    title: "Change Password",
                    onTap: () => navigateAndRefresh(ChangePasswordScreen()),
                  ),
                  buildOption(
                    icon: Icons.credit_card,
                    title: "Saved Cards",
                    onTap: () => navigateAndRefresh(SavedCardsScreen()),
                  ),
                  buildOption(
                    icon: Icons.delete_forever,
                    title: "Delete Account",
                    onTap: () => navigateAndRefresh(DeleteAccountScreen()),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}