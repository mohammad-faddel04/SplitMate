import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // ✅ NEW: Added for backend state management
import '../../widgets/background.dart';
import '../../widgets/header_brand_large.dart';
import '../../widgets/back_button_round.dart';
import '../../utils/page_transition.dart';
import '../../domain/providers/auth_provider.dart'; // ✅ NEW: Added to connect to your Firebase logic
import 'login_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final emailController = TextEditingController();
  bool _isLoading = false; //Added to handle loading state from your version

  //Changed to async to handle real Firebase calls from your version
  Future<void> sendResetEmail() async {
    final email = emailController.text.trim();

    //Added validation check from your version
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your email address.")),
      );
      return;
    }

    setState(() => _isLoading = true);

    //Integration of your AuthProvider logic
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.sendPasswordResetEmail(email);

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (success) {
      // Show message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("A password reset email has been sent."),
          backgroundColor: Colors.green, // ✅ NEW: Added success color
          duration: Duration(seconds: 2),
        ),
      );

      // Wait 2 seconds then go back:
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            ModernPageTransition(page: const LoginScreen()),
          );
        }
      });
    } else {
      //Error handling from your version
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? "Failed to send reset email"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: Background(
        child: SafeArea(
          child: Stack(
            children: [
              const BackButtonRound(),
              Column(
                children: [
                  const HeaderBrandLarge(centered: true),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Container(
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .92),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Reset Password",
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0A4A6A),
                              ),
                            ),
                            const SizedBox(height: 15),
                            const Text(
                              "Enter your email and we’ll send you a reset link.",
                              style: TextStyle(fontSize: 15),
                            ),
                            const SizedBox(height: 15),
                            TextField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress, // Added keyboard type
                              enabled: !_isLoading, //Disable while loading
                              decoration: InputDecoration(
                                labelText: "Email",
                                filled: true,
                                fillColor: Colors.white,
                                prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF0A4A6A)), // ✅ NEW: Added icon
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Center(
                              child: GestureDetector(
                                onTap: _isLoading ? null : sendResetEmail, //Prevent double tap
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 40, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0A4A6A),
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: _isLoading 
                                    ? const SizedBox( //Added loading spinner
                                        height: 24, 
                                        width: 24, 
                                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                                      )
                                    : const Text(
                                        "Send Reset Link",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}