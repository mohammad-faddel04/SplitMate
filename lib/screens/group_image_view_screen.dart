// ignore_for_file: deprecated_member_use

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class GroupImageViewScreen extends StatefulWidget {
  final String imagePath;

  const GroupImageViewScreen({super.key, required this.imagePath});

  @override
  State<GroupImageViewScreen> createState() => _GroupImageViewScreenState();
}

class _GroupImageViewScreenState extends State<GroupImageViewScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;

  double verticalDrag = 0.0;
  bool shouldClose = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );

    _opacity = Tween<double>(begin: 0, end: 1).animate(_controller);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void closeViewer() {
    _controller.reverse().then((_) {
      Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: (details) {
        verticalDrag += details.delta.dy;
        if (verticalDrag.abs() > 70) {
          shouldClose = true;
        }
      },
      onVerticalDragEnd: (_) {
        if (shouldClose) {
          closeViewer();
        } else {
          verticalDrag = 0;
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: FadeTransition(
          opacity: _opacity,
          child: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4,
                  boundaryMargin: const EdgeInsets.all(40),
                  // ✅ LOCAL STORAGE ONLY: Works for Camera & Gallery files
                  child: (kIsWeb || widget.imagePath.startsWith('http') || widget.imagePath.startsWith('blob'))
                      ? Image.network(
                          widget.imagePath,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, color: Colors.white, size: 50),
                        )
                      : Image.file(
                          File(widget.imagePath),
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, color: Colors.white, size: 50),
                        ),
                ),
              ),

              // Close button
              SafeArea(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: GestureDetector(
                      onTap: closeViewer,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.20),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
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