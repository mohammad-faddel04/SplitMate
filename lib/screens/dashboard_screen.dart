// ignore_for_file: prefer_const_constructors, deprecated_member_use
//change back

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ✅ LOGIC: Import Backend
import '../domain/providers/auth_provider.dart';
import '../domain/providers/user_provider.dart';
import '../widgets/background.dart';
import '../widgets/header_brand_large.dart';

import '../widgets/universal_avatar.dart';

// ✅ UI: Import Screens
import 'add_payment_method_screen.dart';
import 'create_group_screen.dart';
import 'view_groups_screen.dart';
import 'notification_center_screen.dart';
import '../domain/providers/notification_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().currentUser;
      if (user != null) {
        // ✅ INITIALIZE DATA: Start listening to User Profile & Notifications
        context.read<UserProvider>().listenToUser(user.uid);
        context.read<NotificationProvider>().init(user.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // ✅ LOGIC: Watch the AuthProvider to update the UI when profile changes
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser; 
    final userName = user?.name ?? "User"; 

    return Scaffold(
      body: Background(
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),

              /// ✅ UI: Header with Notification Bell
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Brand Logo (Left)
                    const SizedBox(height: 40, child: HeaderBrandLarge(showName: false)), // Small logo only
                    
                    // Notification Bell (Right)
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NotificationCenterScreen())),
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2)),
                          ],
                        ),
                        child: Icon(Icons.notifications_outlined, color: Color(0xFF0A4A6A), size: 26),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 10),

              /// ✅ UI: Custom Header with Live User Info
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    // Profile Pic Logic
                    UniversalAvatar(
                      imageUrl: user?.profilePictureUrl,
                      name: userName,
                      radius: 28,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        "Welcome, $userName!",
                        style: TextStyle(
                          fontSize: 22, 
                          fontWeight: FontWeight.bold, 
                          color: Color(0xFF0A4A6A)
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// ✅ UI: MENU OPTIONS (Using Second UI buildOption design)
              Expanded(
                child: SingleChildScrollView(
                  physics: BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      _buildOption(
                        context,
                        icon: Icons.add_circle,
                        title: "Create Group",
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CreateGroupScreen())),
                      ),
                      _buildOption(
                        context,
                        icon: Icons.group,
                        title: "View Groups",
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ViewGroupsScreen())),
                      ),
                      _buildOption(
                        context,
                        icon: Icons.credit_card,
                        title: "Add Payment Method",
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddPaymentMethodScreen())),
                      ),
                      SizedBox(height: 25),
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

  /// ✅ UI: Option tile builder (From Second UI)
  Widget _buildOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        padding: EdgeInsets.symmetric(horizontal: 22, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Color(0xFF0A4A6A).withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Color(0xFF0A4A6A), size: 26),
            ),
            SizedBox(width: 16),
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
}