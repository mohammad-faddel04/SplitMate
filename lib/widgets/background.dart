import 'package:flutter/material.dart';

class Background extends StatelessWidget {
  final Widget child;
  final bool safeMode; //prevents freezing

  const Background({super.key, required this.child, this.safeMode = false});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/images/appbg.png',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) {
              // If image fails → white screen FIX
              return Container(color: Colors.white);
            },
          ),
        ),

        Positioned.fill(child: child),
      ],
    );
  }
}
