// ignore_for_file: deprecated_member_use, prefer_const_constructors, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/background.dart';
import '../../widgets/header_brand_large.dart';
import '../../widgets/back_button_round.dart';
import '../../utils/page_transition.dart';
import '../../domain/providers/auth_provider.dart';
import 'login_screen.dart';
import '../home_shell.dart';

// ✅ IMPORT YOUR VALIDATORS (Adjust path if needed)
import '../../utils/validator.dart'; 

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  // ✅ 1. Add a GlobalKey for the Form
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isPasswordHidden = true;
  bool _isLoading = false; 

  // --- LOGIC ---
  Future<void> _handleSignUp() async {
    // ✅ 2. Validate inputs BEFORE calling Firebase
    // This stops "Badly formatted" errors for things like "samer@gmail" (missing .com)
    if (!_formKey.currentState!.validate()) {
      return; 
    }

    // Prepare clean data
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    setState(() => _isLoading = true); 

    // Call Provider
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.signUp(name, email, password);

    if (!mounted) return;
    setState(() => _isLoading = false); 

    if (success) {
      Navigator.pushReplacement(
        context,
        ModernPageTransition(page: const HomeShell()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? "Sign up failed"),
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
                          color: Colors.white.withOpacity(0.92),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        // ✅ 3. Wrap inputs in a Form widget
                        child: Form(
                          key: _formKey,
                          child: SingleChildScrollView( // Added scroll to prevent overflow on small screens
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Create Account",
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0A4A6A),
                                  ),
                                ),
                                const SizedBox(height: 15),
                                
                                // FULL NAME (Converted to TextFormField)
                                TextFormField(
                                  controller: nameController,
                                  validator: Validators.validateName, // ✅ Uses your validator
                                  enabled: !_isLoading, 
                                  decoration: InputDecoration(
                                    labelText: "Full Name",
                                    filled: true,
                                    fillColor: Colors.white,
                                    prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF0A4A6A)),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(25),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 15),
            
                                // EMAIL (Converted to TextFormField)
                                TextFormField(
                                  controller: emailController,
                                  validator: Validators.validateEmail, // ✅ Uses your validator
                                  keyboardType: TextInputType.emailAddress,
                                  enabled: !_isLoading,
                                  decoration: InputDecoration(
                                    labelText: "Email",
                                    filled: true,
                                    fillColor: Colors.white,
                                    prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF0A4A6A)),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(25),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 15),
            
                                // PASSWORD (Converted to TextFormField)
                                TextFormField(
                                  controller: passwordController,
                                  validator: Validators.validatePassword, // ✅ Uses your validator
                                  obscureText: isPasswordHidden,
                                  enabled: !_isLoading,
                                  decoration: InputDecoration(
                                    labelText: "Password",
                                    filled: true,
                                    fillColor: Colors.white,
                                    prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF0A4A6A)),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(25),
                                      borderSide: BorderSide.none,
                                    ),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        isPasswordHidden
                                            ? Icons.visibility_off
                                            : Icons.visibility,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          isPasswordHidden = !isPasswordHidden;
                                        });
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 25), // Increased spacing for button
            
                                // SIGN UP BUTTON
                                Center(
                                  child: GestureDetector(
                                    onTap: _isLoading ? null : _handleSignUp,
                                    child: Container(
                                      width: double.infinity, 
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 40,
                                        vertical: 12,
                                      ),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF0A4A6A),
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      child: _isLoading 
                                        ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                        : const Text(
                                            "Sign Up",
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
            
                                // ALREADY HAVE ACCOUNT
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      "Already have an account? ",
                                      style: TextStyle(fontSize: 15),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          ModernPageTransition(
                                            page: const LoginScreen(),
                                          ),
                                        );
                                      },
                                      child: const Text(
                                        "Log In",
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