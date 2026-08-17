// ignore_for_file: deprecated_member_use, use_build_context_synchronously, prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // ✅ NEW: For Backend
import '../../widgets/background.dart';
import '../../widgets/header_brand_large.dart';
import '../../domain/providers/auth_provider.dart'; // ✅ NEW: Your Logic

class ChangeEmailScreen extends StatefulWidget {
  const ChangeEmailScreen({super.key});

  @override
  State<ChangeEmailScreen> createState() => _ChangeEmailScreenState();
}

class _ChangeEmailScreenState extends State<ChangeEmailScreen> {
  final TextEditingController emailController = TextEditingController();
  
  // ✅ LOGIC: Added loading state from Code #2
  bool _isLoading = false; 

  // ✅ LOGIC: Your backend function wrapped to fit the Friend's UI
  Future<void> _handleSave() async {
    // 1. Unfocus keyboard (UI Polish)
    FocusScope.of(context).unfocus();
    final newEmail = emailController.text.trim();

    // 2. Validation (Kept from Friend's code)
    if (newEmail.isEmpty || !newEmail.contains("@") || !newEmail.contains(".")) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter a valid email address"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // 3. Start Loading (Your Logic)
    setState(() => _isLoading = true);

    // 4. Call Backend (Replaced SharedPreferences with AuthProvider)
    final provider = Provider.of<AuthProvider>(context, listen: false);
    final success = await provider.updateEmail(newEmail);

    // 5. Stop Loading (Your Logic)
    if (!mounted) return;
    setState(() => _isLoading = false);

    // 6. Handle Success/Failure
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Verification email sent! Please check your inbox."),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Color(0xFF0A4A6A),
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? "Failed to update email"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: Background(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 10),

                /// ⭐ UI KEEP: PERFECT CENTERED HEADER (From Code #1)
                Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20, top: 10),
                  child: SizedBox(
                    height: 60,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        /// LEFT BACK BUTTON
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              height: 45,
                              width: 45,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.arrow_back,
                                color: Color(0xFF0A4A6A),
                                size: 22,
                              ),
                            ),
                          ),
                        ),

                        /// CENTER LOGO
                        const Center(
                          child: SizedBox(
                            width: 50,
                            child: HeaderBrandLarge(), 
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                /// ⭐ UI KEEP: TITLE
                const Text(
                  "Change Email",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0A4A6A),
                    decoration: TextDecoration.none,
                  ),
                ),

                const SizedBox(height: 20),

                /// ⭐ UI KEEP: WHITE CARD
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 28),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 20,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "New Email Address",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0A4A6A),
                          decoration: TextDecoration.none,
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        enabled: !_isLoading, // ✅ LOGIC: Disable while loading
                        style: const TextStyle(
                          decoration: TextDecoration.none,
                          color: Colors.black87,
                        ),
                        decoration: InputDecoration(
                          hintText: "Enter new email",
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                /// ⭐ UI KEEP: SAVE BUTTON
                ElevatedButton(
                  // ✅ LOGIC: Connect button to _handleSave
                  onPressed: _isLoading ? null : _handleSave, 
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0A4A6A),
                    // ⭐ UI KEEP: Exact padding from Code #1
                    padding: const EdgeInsets.symmetric(
                      horizontal: 60,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  // ✅ LOGIC: Show spinner if loading, otherwise show Text
                  child: _isLoading 
                    ? const SizedBox(
                        height: 20, 
                        width: 20, 
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                      )
                    : const Text(
                        "Save",
                        style: TextStyle(
                          fontSize: 17,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.none,
                        ),
                      ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}