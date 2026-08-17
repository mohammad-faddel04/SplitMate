// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';

class HeaderBrandLarge extends StatelessWidget {
  final bool centered;
  final bool showName;

  const HeaderBrandLarge({
    super.key,
    this.centered = false,
    this.showName = false, // 🔥 DEFAULT FIX — logo ONLY unless you enable text
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: centered ? Alignment.center : Alignment.centerLeft,
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: centered
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          // LOGO ONLY
          Image.asset(
            'assets/images/splitmate_logo.png',
            width: 50,
            height: 50,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) =>
                Icon(Icons.error, color: Colors.red, size: 40),
          ),

          if (showName) ...[
            SizedBox(width: 10),
            Flexible(
              child: Text(
                "SplitMate",
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0A8F8F),
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
