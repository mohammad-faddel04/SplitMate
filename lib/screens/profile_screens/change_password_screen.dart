// ignore_for_file: deprecated_member_use, prefer_const_constructors, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // ✅ NEW: For Backend
import '../../widgets/background.dart';
import '../../widgets/header_brand_large.dart';
import '../../domain/providers/auth_provider.dart'; // ✅ NEW: Your Logic

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final oldPassword = TextEditingController();
  final newPassword = TextEditingController();
  final confirmPassword = TextEditingController();

  bool hideOld = true;
  bool hideNew = true;
  bool hideConfirm = true;

  // ✅ LOGIC: Loading state
  bool _isLoading = false;

  // ✅ LOGIC: Handle Password Change
  Future<void> _handleSave() async {
    // 1. Unfocus keyboard
    FocusScope.of(context).unfocus();

    final oldPwd = oldPassword.text.trim();
    final newPwd = newPassword.text.trim();
    final confirmPwd = confirmPassword.text.trim();

    // 2. Validation
    if (oldPwd.isEmpty || newPwd.isEmpty || confirmPwd.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all fields"), backgroundColor: Colors.red),
      );
      return;
    }

    if (newPwd != confirmPwd) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("New passwords do not match"), backgroundColor: Colors.red),
      );
      return;
    }

    if (newPwd.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password must be at least 6 characters"), backgroundColor: Colors.red),
      );
      return;
    }

    // 3. Start Loading
    setState(() => _isLoading = true);

    // 4. Call Backend
    final provider = Provider.of<AuthProvider>(context, listen: false);
    // ⚠️ Make sure changePassword(old, new) exists in your AuthProvider!
    final success = await provider.updatePassword(oldPwd, newPwd);

    // 5. Stop Loading
    if (!mounted) return;
    setState(() => _isLoading = false);

    // 6. Handle Result
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Password updated successfully!"),
          backgroundColor: Color(0xFF0A4A6A),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? "Failed to update password"),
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
          child: Column(
            children: [
              const SizedBox(height: 10),

              /// ⭐ UI KEEP: PERFECT CENTERED HEADER
              SizedBox(
                height: 60,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // LEFT BACK BUTTON
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12),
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
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // ⭐ CENTERED LOGO
                    const SizedBox(
                      width: 70,
                      child: Center(child: HeaderBrandLarge()),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                "Change Password",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0A4A6A),
                  decoration: TextDecoration.none,
                ),
              ),

              const SizedBox(height: 10),

              /// ⭐ SCROLLABLE CONTENT
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),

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
                            // OLD PASSWORD
                            const Text(
                              "Old Password",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0A4A6A),
                                decoration: TextDecoration.none,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: oldPassword,
                              obscureText: hideOld,
                              enabled: !_isLoading, // Disable when loading
                              decoration: InputDecoration(
                                hintText: "Enter old password",
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    hideOld
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: const Color(0xFF0A4A6A),
                                  ),
                                  onPressed: () =>
                                      setState(() => hideOld = !hideOld),
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // NEW PASSWORD
                            const Text(
                              "New Password",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0A4A6A),
                                decoration: TextDecoration.none,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: newPassword,
                              obscureText: hideNew,
                              enabled: !_isLoading, // Disable when loading
                              decoration: InputDecoration(
                                hintText: "Enter new password",
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    hideNew
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: const Color(0xFF0A4A6A),
                                  ),
                                  onPressed: () =>
                                      setState(() => hideNew = !hideNew),
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // CONFIRM PASSWORD
                            const Text(
                              "Confirm Password",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0A4A6A),
                                decoration: TextDecoration.none,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: confirmPassword,
                              obscureText: hideConfirm,
                              enabled: !_isLoading, // Disable when loading
                              decoration: InputDecoration(
                                hintText: "Re-enter new password",
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    hideConfirm
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: const Color(0xFF0A4A6A),
                                  ),
                                  onPressed: () => setState(
                                    () => hideConfirm = !hideConfirm,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),

                      // SAVE BUTTON
                      ElevatedButton(
                        onPressed: _isLoading ? null : _handleSave, // ✅ LOGIC
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0A4A6A),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 60,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _isLoading 
                          ? const SizedBox( // ✅ LOGIC: Spinner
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
}