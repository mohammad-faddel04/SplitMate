// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../widgets/background.dart';

class AboutSplitMatePage extends StatelessWidget {
  const AboutSplitMatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Background(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _topBar(context, "About SplitMate"),
              const SizedBox(height: 25),
              Center(
                child: Image.asset(
                  "assets/images/splitmate_logo.png",
                  width: 90,
                ),
              ),
              const SizedBox(height: 15),
              const Center(
                child: Text(
                  "SplitMate",
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 25),
              _infoCard(
                title: "Our Mission",
                body:
                    "SplitMate provides a simple and fair way to manage shared expenses across friends, family, and groups.",
              ),
              _infoCard(
                title: "Why SplitMate?",
                body:
                    "We remove confusion, save time, and make group payments clear, easy, and stress-free.",
              ),
              _infoCard(
                title: "Version",
                body: "1.0.0",
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context, String title) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_rounded, size: 26),
          onPressed: () => Navigator.pop(context),
        ),
        Text(
          title,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _infoCard({required String title, required String body}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.93),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            body,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
              height: 1.35,
            ),
          )
        ],
      ),
    );
  }
}
