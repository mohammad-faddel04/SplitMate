import 'dart:io';
import 'package:flutter/foundation.dart'; // ✅ Required for kIsWeb
import 'package:flutter/material.dart';

class UniversalAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? name; // For fallback initials
  final File? fileImage; // For local preview
  final double radius;
  final VoidCallback? onTap;

  const UniversalAvatar({
    super.key,
    this.imageUrl,
    this.name,
    this.fileImage,
    this.radius = 24.0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF0A4A6A).withValues(alpha: 0.12),
          // Optional: Add a white border for better contrast on colored backgrounds
          border: Border.all(color: Colors.white, width: 2), 
          boxShadow: [
             BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipOval(
          child: _buildImageContent(),
        ),
      ),
    );
  }

  Widget _buildImageContent() {
    // 1. Local File (Priority: High - usually for immediate preview)
    // ⚠️ CRITICAL FIX: Image.file crashes on Web. We must check !kIsWeb.
    if (!kIsWeb && fileImage != null) {
      return Image.file(
        fileImage!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }

    // 2. Network Image (Remote URL OR Web Blob URL)
    if (imageUrl != null && imageUrl!.trim().isNotEmpty) {
      final url = imageUrl!.trim();
      if (url.startsWith('http') || url.startsWith('blob:')) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(
            child: SizedBox(
              width: 15, 
              height: 15, 
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
           // On error (404, DNS, etc.), show fallback
           return Container(
             color: const Color(0xFF0A4A6A).withValues(alpha: 0.12),
             alignment: Alignment.center,
             child: _buildFallback(),
           );
        },
      );
      }
    }

    // 3. Default Fallback
    return Container(
      alignment: Alignment.center,
      color: const Color(0xFF0A4A6A).withValues(alpha: 0.12),
      child: _buildFallback(),
    );
  }

  Widget _buildFallback() {
    if (name != null && name!.isNotEmpty) {
      // Get initials (max 2 characters)
      final parts = name!.trim().split(' ');
      String initials = '';
      if (parts.isNotEmpty) {
        initials = parts[0][0]; // First Name Initial
        if (parts.length > 1) {
          initials += parts[1][0]; // Last Name Initial
        }
      }
      return Text(
        initials.toUpperCase(),
        style: TextStyle(
          fontSize: radius * 0.8, // Dynamic sizing based on radius
          fontWeight: FontWeight.bold,
          color: const Color(0xFF0A4A6A),
        ),
      );
    }
    
    // No name provided? Generic Icon
    return Icon(
      Icons.person,
      size: radius * 1.2,
      color: const Color(0xFF0A4A6A),
    );
  }
}
