// ignore_for_file: deprecated_member_use, prefer_const_constructors

import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 1; // Middle item = Home

  // Logic: Screens list for navigation
  final List<Widget> _screens = [
    ProfileScreen(),
    DashboardScreen(key: PageStorageKey('Dashboard')), // ✅ Added Key to preserve scroll state
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xffF7F9FC),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.1, 0),
              end: Offset.zero,
            ).animate(anim),
            child: child,
          ),
        ),
        child: _screens[_index],
      ),
      bottomNavigationBar: _buildAnimatedNavBar(),
    );
  }

  // ================================================================
  // NAV BAR UI (Friend's Design)
  // ================================================================

  Widget _buildAnimatedNavBar() {
    return Container(
      height: 65, // ⬅️ smaller navbar
      margin: EdgeInsets.only(left: 20, right: 20, bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(icon: Icons.person, label: "Profile", idx: 0),
          _navItem(
            icon: Icons.home_filled,
            label: "Home",
            idx: 1,
            isCenter: true,
          ),
          _navItem(icon: Icons.settings, label: "Settings", idx: 2),
        ],
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required String label,
    required int idx,
    bool isCenter = false,
  }) {
    final bool active = _index == idx;

    return GestureDetector(
      onTap: () {
        setState(() => _index = idx);
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 250),
        padding: EdgeInsets.symmetric(
          horizontal: 18,
          vertical: isCenter ? 6 : 10,
        ),
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFF0A4A6A).withOpacity(0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: isCenter ? 30 : 26,
              color: active ? const Color(0xFF0A4A6A) : Colors.grey,
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: active ? 13 : 12,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? const Color(0xFF0A4A6A) : Colors.grey,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}