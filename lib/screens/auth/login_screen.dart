// ignore_for_file: deprecated_member_use, prefer_const_constructors, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // ✅ NEW: Added to access AuthProvider
import '../../widgets/background.dart';
import '../../widgets/header_brand_large.dart';
import '../../utils/page_transition.dart';
// --- NEW IMPORT: Connected to your Firebase logic folder ---
import '../../domain/providers/auth_provider.dart';
import '../home_shell.dart';
import 'signup_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isPasswordHidden = true;
  
  // --- NEW STATE: Added from your version to handle the loading spinner ---
  bool _isLoading = false; 

  // --- LOGIC: Merged your Firebase Login function into the friend's structure ---
  void _handleLogin() async {
    // Basic validation from your version to prevent empty calls
    if (emailController.text.isEmpty || passwordController.text.isEmpty) return;

    setState(() => _isLoading = true); // Start spinner

    //Calling AuthProvider for backend communication
    final provider = Provider.of<AuthProvider>(context, listen: false);
    final success = await provider.login(
      emailController.text.trim(), 
      passwordController.text.trim()
    );

    if (!mounted) return;
    setState(() => _isLoading = false); // Stop spinner

    if (success) {
      // Navigate to the main app (Friend's navigation choice)
      Navigator.pushReplacement(context, ModernPageTransition(page: const HomeShell()));
    } else {
      // Show error from Firebase (Your logic version)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? "Login failed"), 
          backgroundColor: Colors.red
        )
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: true, // 👈 important fix preserved
      body: Background(
        child: SafeArea(
          child: SingleChildScrollView(
            // 👈 allows layout to move up with keyboard preserved
            padding: EdgeInsets.only(bottom: 20),
            child: Column(
              children: [
                const HeaderBrandLarge(centered: true),
                const SizedBox(height: 20),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.92),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Log in to continue",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0A4A6A),
                          ),
                        ),
                        const SizedBox(height: 15),

                        // EMAIL
                        TextField(
                          controller: emailController,
                          //Added specific keyboard type for better UX
                          keyboardType: TextInputType.emailAddress, 
                          enabled: !_isLoading, // Disable during login
                          decoration: InputDecoration(
                            labelText: "Email",
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25),
                              borderSide: BorderSide.none,
                            ),
                            //Added icon from your logic version
                            prefixIcon: Icon(Icons.email_outlined, color: Color(0xFF0A4A6A)),
                          ),
                        ),
                        const SizedBox(height: 15),

                        // PASSWORD
                        TextField(
                          controller: passwordController,
                          obscureText: isPasswordHidden,
                          enabled: !_isLoading, // Disable during login
                          decoration: InputDecoration(
                            labelText: "Password",
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25),
                              borderSide: BorderSide.none,
                            ),
                            // ✅ NEW: Added icon from your logic version
                            prefixIcon: Icon(Icons.lock_outline, color: Color(0xFF0A4A6A)),
                            suffixIcon: IconButton(
                              icon: Icon(
                                isPasswordHidden
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.grey, // Preserved friend's style
                              ),
                              onPressed: () {
                                setState(() {
                                  isPasswordHidden = !isPasswordHidden;
                                });
                              },
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              ModernPageTransition(
                                page: const ForgotPasswordScreen(),
                              ),
                            );
                          },
                          child: const Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              "Forgot Password?",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0A4A6A),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // LOGIN BUTTON
                        Center(
                          child: GestureDetector(
                            // ✅ UPDATED: Call your new _handleLogin instead of standard navigation
                            onTap: _isLoading ? null : _handleLogin, 
                            child: Container(
                              width: double.infinity, // Ensures consistent button size
                              padding: EdgeInsets.symmetric(
                                horizontal: 40,
                                vertical: 12,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Color(0xFF0A4A6A),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              // ✅ UPDATED: Show Spinner if loading, else show original Text
                              child: _isLoading 
                                  ? SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Text(
                                      "Log In",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 17,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Don't have an account? "),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  ModernPageTransition(
                                    page: const SignUpScreen(),
                                  ),
                                );
                              },
                              child: const Text(
                                "Sign Up",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0A4A6A),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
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