// ignore_for_file: prefer_const_constructors, deprecated_member_use, use_build_context_synchronously

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // ✅ FIX: For kIsWeb platform detection
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart'; // ✅ FIX: Request permissions
import 'package:provider/provider.dart'; // ✅ NEW: State Management
import '../../widgets/background.dart';
import '../../widgets/header_brand_large.dart';
import '../../widgets/back_button_round.dart';
import '../../domain/providers/auth_provider.dart'; // ✅ NEW: Backend Connection

class ChangePictureScreen extends StatefulWidget {
  const ChangePictureScreen({super.key});

  @override
  State<ChangePictureScreen> createState() => _ChangePictureScreenState();
}

class _ChangePictureScreenState extends State<ChangePictureScreen> {
  File? _pickedFile; // Only used for the immediate preview before upload finishes
  final ImagePicker picker = ImagePicker();
  
  // ✅ LOGIC: Loading state for upload
  bool _isLoading = false;

  // ✅ LOGIC: Handle Image Upload (Mobile)
  Future<void> _handleUpload(File file) async {
    setState(() {
      _pickedFile = file;
      _isLoading = true; 
    });

    final provider = Provider.of<AuthProvider>(context, listen: false);
    final success = await provider.updateProfilePicture(file);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Profile picture updated!"),
          backgroundColor: Color(0xFF0A4A6A),
        ),
      );
    } else {
      // If failed, revert the preview
      setState(() => _pickedFile = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? "Failed to upload image"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ✅ LOGIC: Handle Image Upload (Web)
  Future<void> _handleUploadWeb(XFile xFile) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final bytes = await xFile.readAsBytes();
      final provider = Provider.of<AuthProvider>(context, listen: false);
      final success = await provider.updateProfilePictureWeb(bytes, xFile.name);

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Profile picture updated!"),
            backgroundColor: Color(0xFF0A4A6A),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage ?? "Failed to upload image"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  Future pickFromGallery() async {
    if (_isLoading) return;
    try {
      // ✅ FIX: Request permission only on mobile platforms
      if (!kIsWeb) {
        final status = await Permission.photos.request();
        
        if (status.isDenied) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Gallery permission denied"), backgroundColor: Colors.red),
          );
          return;
        }
        
        if (status.isPermanentlyDenied) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Open settings to allow gallery access"),
              backgroundColor: Colors.orange,
              action: SnackBarAction(label: "Settings", onPressed: openAppSettings),
            ),
          );
          return;
        }
      }
      
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        // ✅ FIX: On web, XFile.path doesn't work - use XFile directly
        if (kIsWeb) {
          await _handleUploadWeb(picked);
        } else {
          final file = File(picked.path);
          if (await file.exists()) {
            await _handleUpload(file);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("File not found"), backgroundColor: Colors.red),
            );
          }
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  Future takePhoto() async {
    if (_isLoading) return;
    try {
      // ✅ FIX: Request camera permission only on mobile (web doesn't support camera in image_picker)
      if (!kIsWeb) {
        final status = await Permission.camera.request();
        
        if (status.isDenied) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Camera permission denied"), backgroundColor: Colors.red),
          );
          return;
        }
        
        if (status.isPermanentlyDenied) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Open settings to allow camera access"),
              backgroundColor: Colors.orange,
              action: SnackBarAction(label: "Settings", onPressed: openAppSettings),
            ),
          );
          return;
        }
      } else {
        // ✅ Web doesn't support camera in image_picker
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Camera not supported on web. Use gallery instead."),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
      
      final picked = await picker.pickImage(source: ImageSource.camera);
      if (picked != null) {
        final file = File(picked.path);
        // ✅ FIX: Skip file.exists() check on web
        if (kIsWeb || await file.exists()) {
          await _handleUpload(file);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("File not found"), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  Future removePicture() async {
     // Note: Your current AuthProvider didn't have a specific deleteProfilePicture() function.
     // For now, I'll just clear the local preview. 
     // You should add a delete function to your backend if you want to remove it from Firebase too.
    setState(() => _pickedFile = null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Picture removed from view (Backend delete pending)"),
        backgroundColor: Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ✅ NEW: Get current user to show existing network image
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    return Background(
      child: SafeArea(
        child: SelectionContainer.disabled(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 10),

                /// ⭐ FIXED HEADER
                SizedBox(
                  height: 60,
                  child: Stack(
                    alignment: Alignment.center,
                    children: const [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: BackButtonRound(),
                      ),
                      Center(
                        child: SizedBox(
                          width: 60,
                          child: HeaderBrandLarge(
                            centered: true,
                            showName: false,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                Text(
                  "Change Picture",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0A4A6A),
                    decoration: TextDecoration.none,
                  ),
                ),

                SizedBox(height: 30),

                /// ⭐ PROFILE PICTURE CARD
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 12,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: Color(0xFF0A4A6A).withOpacity(0.2),
                            // ✅ LOGIC: Priority: 1. Picked File, 2. Firebase URL, 3. Null
                            backgroundImage: _pickedFile != null
                                ? FileImage(_pickedFile!) as ImageProvider
                                : (user?.profilePictureUrl != null && user!.profilePictureUrl!.isNotEmpty
                                    ? NetworkImage(user.profilePictureUrl!)
                                    : null),
                            child: (_pickedFile == null && (user?.profilePictureUrl == null || user!.profilePictureUrl!.isEmpty))
                                ? Icon(
                                    Icons.person,
                                    size: 55,
                                    color: Color(0xFF0A4A6A),
                                  )
                                : null,
                          ),
                          
                          // ✅ LOGIC: Show spinner on top if uploading
                          if (_isLoading)
                            Container(
                              height: 100,
                              width: 100,
                              decoration: BoxDecoration(
                                color: Colors.black38,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: CircularProgressIndicator(color: Colors.white),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 12),
                      Text(
                        "Current Profile Picture",
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF0A4A6A),
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 30),

                /// ⭐ OPTION TILES
                _optionTile(
                  icon: Icons.image,
                  text: "Choose from Gallery",
                  onTap: pickFromGallery,
                ),
                _optionTile(
                  icon: Icons.camera_alt,
                  text: "Take a Photo",
                  onTap: takePhoto,
                ),
                _optionTile(
                  icon: Icons.delete,
                  text: "Remove Picture",
                  onTap: removePicture,
                  textColor: Colors.red,
                  iconColor: Colors.red,
                ),

                SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _optionTile({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
    Color textColor = const Color(0xFF0A4A6A),
    Color iconColor = const Color(0xFF0A4A6A),
  }) {
    return GestureDetector(
      onTap: _isLoading ? null : onTap, // Disable clicks while uploading
      child: Container(
        margin: EdgeInsets.only(bottom: 14),
        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.92),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 24, color: iconColor),
            SizedBox(width: 16),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: iconColor),
          ],
        ),
      ),
    );
  }
}