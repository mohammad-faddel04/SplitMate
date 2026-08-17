// ignore_for_file: prefer_const_constructors, deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // ✅ NEW: State Management
import '../../widgets/background.dart';
import '../../widgets/header_brand_large.dart';
import '../../widgets/back_button_round.dart';
import '../../domain/providers/auth_provider.dart'; // ✅ NEW: Backend Connection
import '../../utils/page_transition.dart'; // ✅ NEW: Navigation
import '../auth/login_screen.dart'; // ✅ NEW: Redirect target

// ✅ UPDATED: Changed to StatefulWidget to handle loading state
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  // ✅ LOGIC: Track if deletion is in progress
  bool _isLoading = false;

  // ✅ LOGIC: The actual delete function
  Future<void> _handleDeleteAccount() async {
    // 1. Close the dialog first
    Navigator.pop(context); 

    // 2. Show loading spinner on the main screen
    setState(() => _isLoading = true);

    // 3. Call Backend
    final provider = Provider.of<AuthProvider>(context, listen: false);
    
    // ⚠️ Ensure deleteAccount() exists in your AuthProvider
    final success = await provider.deleteAccount();

    // 4. Handle Result
    if (success) {
      // Clear navigation stack and go to Login
      Navigator.pushAndRemoveUntil(
        context,
        ModernPageTransition(page: const LoginScreen()),
        (route) => false,
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Account deleted successfully."),
          backgroundColor: Colors.grey,
        ),
      );
    } else {
      // If failed, stop loading and show error
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage ?? "Failed to delete account"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void showConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Delete Account"),
        content: Text(
          "Are you absolutely sure?\n\nThis action cannot be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          TextButton(
            // ✅ LOGIC: Hooked up the delete function
            onPressed: _handleDeleteAccount,
            child: Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Background(
      child: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 20),
            BackButtonRound(),
            HeaderBrandLarge(centered: true),
            SizedBox(height: 10),

            Text(
              "Delete Account",
              style: TextStyle(
                color: Color(0xFF0A4A6A),
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 20),

            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        children: const [
                          Text(
                            "Warning",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                          SizedBox(height: 12),
                          Text(
                            "Deleting your account will remove all your data, payment methods, groups, and history permanently. This action cannot be undone.",
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.black87,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 35),

                    // ⭐ DELETE BUTTON (With Loading State)
                    _isLoading 
                      ? CircularProgressIndicator(color: Colors.red) // Show spinner if deleting
                      : GestureDetector(
                          onTap: () => showConfirmDialog(context),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              vertical: 15,
                              horizontal: 35,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.shade600,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              "Delete My Account",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    SizedBox(height: 25),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}