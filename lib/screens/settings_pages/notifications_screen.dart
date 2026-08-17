// ignore_for_file: prefer_const_constructors, deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // ✅ NEW: Backend Connection
import '../../widgets/background.dart';
import '../../widgets/header_brand_large.dart';
import '../../widgets/back_button_round.dart';
import '../../domain/providers/user_provider.dart'; // ✅ NEW: Backend Connection

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // ✅ LOGIC: Backend State
  bool pushNotifications = true;
  bool emailNotifications = false;
  bool smsNotifications = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  // ✅ LOGIC: Fetch from Provider
  Future<void> _loadSettings() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    // ⚠️ Ensure getNotificationSettings() exists in UserProvider
    await userProvider.getNotificationSettings();

    if (mounted) {
      final settings = userProvider.notificationSettings;
      setState(() {
        pushNotifications = settings['push'] ?? true;
        emailNotifications = settings['email'] ?? false;
        smsNotifications = settings['sms'] ?? false;
        _isLoading = false;
      });
    }
  }

  // ✅ LOGIC: Update Provider
  Future<void> _toggleSetting(String key, bool value) async {
    setState(() {
      if (key == 'push') pushNotifications = value;
      if (key == 'email') emailNotifications = value;
      if (key == 'sms') smsNotifications = value;
    });

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    // ⚠️ Ensure updateNotificationSetting() exists in UserProvider
    await userProvider.updateNotificationSetting(key, value);
  }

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
              /// ⭐ FIXED TOP HEADER (NO showName ANYMORE)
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
                      // LEFT BUTTON
                      Positioned(left: 0, child: BackButtonRound()),

                      // CENTER LOGO (automatically centered)
                      Center(
                        child: SizedBox(width: 60, child: HeaderBrandLarge()),
                      ),

                      // RIGHT EMPTY SPACE
                      Positioned(right: 0, child: SizedBox(width: 45)),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 10),

              // TITLE
              Text(
                "Notifications",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0A4A6A),
                ),
              ),

              SizedBox(height: 20),

              Expanded(
                child: _isLoading
                    ? Center(child: CircularProgressIndicator(color: Color(0xFF0A4A6A)))
                    : ListView(
                        padding: EdgeInsets.symmetric(horizontal: 28),
                        children: [
                          _switchTile(
                            title: "Push Notifications",
                            value: pushNotifications,
                            // ✅ LOGIC: Hooked up
                            onChanged: (v) => _toggleSetting('push', v),
                          ),
                          _switchTile(
                            title: "Email Notifications",
                            value: emailNotifications,
                            // ✅ LOGIC: Hooked up
                            onChanged: (v) => _toggleSetting('email', v),
                          ),
                          _switchTile(
                            title: "SMS Notifications",
                            value: smsNotifications,
                            // ✅ LOGIC: Hooked up
                            onChanged: (v) => _toggleSetting('sms', v),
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

  Widget _switchTile({
    required String title,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      margin: EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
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
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Color(0xFF0A4A6A), // Fixed property name for compilation
          ),
        ],
      ),
    );
  }
}