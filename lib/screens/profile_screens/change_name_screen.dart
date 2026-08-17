// ignore_for_file: prefer_const_constructors, deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // ✅ NEW: State Management
import '../../widgets/background.dart';
import '../../widgets/header_brand_large.dart';
import '../../widgets/back_button_round.dart';
import '../../domain/providers/auth_provider.dart'; // ✅ NEW: Backend Connection

class ChangeNameScreen extends StatefulWidget {
  const ChangeNameScreen({super.key});

  @override
  State<ChangeNameScreen> createState() => _ChangeNameScreenState();
}

class _ChangeNameScreenState extends State<ChangeNameScreen> {
  final TextEditingController nameController = TextEditingController();
  
  // ✅ LOGIC: Loading state for backend sync
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // ✅ LOGIC: Load initial name from Firebase/Provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
      if (user != null) {
        nameController.text = user.name;
      }
    });
  }

  // ✅ LOGIC: The actual update function
  Future<void> _handleSave() async {
    // 1. Validation
    final newName = nameController.text.trim();
    if (newName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Name cannot be empty."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // 2. Start Loading
    setState(() => _isLoading = true);
    FocusScope.of(context).unfocus();

    // 3. Call Backend
    final provider = Provider.of<AuthProvider>(context, listen: false);
    // ⚠️ Ensure updateName() exists in your AuthProvider
    final success = await provider.updateName(newName);

    // 4. Stop Loading
    if (!mounted) return;
    setState(() => _isLoading = false);

    // 5. Feedback
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Name updated successfully"),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? "Failed to update name"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Background(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SelectionContainer.disabled(
            child: Column(
              children: [
                /// ⭐ UI KEEP: HEADER
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: SizedBox(
                    height: 55,
                    child: Stack(
                      children: const [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: BackButtonRound(),
                        ),
                        Center(
                          child: SizedBox(
                            width: 50,
                            child: HeaderBrandLarge(showName: false),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: SizedBox(width: 45),
                        ),
                      ],
                    ),
                  ),
                ),

                /// ⭐ CONTENT
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(top: 10),
                    child: Column(
                      children: [
                        /// Title
                        const Text(
                          "Change Name",
                          style: TextStyle(
                            color: Color(0xFF0A4A6A),
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 20),

                        /// ⭐ UI KEEP: Raised TextBox
                        Container(
                          padding: const EdgeInsets.all(20),
                          margin: const EdgeInsets.symmetric(horizontal: 25),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: nameController,
                            enabled: !_isLoading, // Disable while saving
                            decoration: InputDecoration(
                              labelText: "Full Name",
                              prefixIcon: const Icon(Icons.person),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(
                          height: 25,
                        ), 
                        
                        /// ⭐ UI KEEP: Save Button
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0A4A6A),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 50,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          // ✅ LOGIC: Connect to handler
                          onPressed: _isLoading ? null : _handleSave,
                          // ✅ LOGIC: Spinner
                          child: _isLoading 
                            ? const SizedBox(
                                height: 20, 
                                width: 20, 
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                              )
                            : const Text(
                                "Save",
                                style: TextStyle(color: Colors.white, fontSize: 18),
                              ),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}