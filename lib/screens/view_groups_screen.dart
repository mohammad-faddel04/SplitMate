// ignore_for_file: prefer_const_constructors, deprecated_member_use, use_build_context_synchronously

import 'dart:io';
import 'package:flutter/foundation.dart'; // For kIsWeb check
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../widgets/background.dart';
import '../widgets/back_button_round.dart';
import '../widgets/header_brand_large.dart';
import '../widgets/universal_avatar.dart';
import 'group_details_screen.dart';

// ✅ BACKEND IMPORTS
import '../../domain/entities/group_entity.dart';
import '../../domain/providers/group_provider.dart';
import '../../domain/providers/auth_provider.dart';

class ViewGroupsScreen extends StatefulWidget {
  const ViewGroupsScreen({super.key});

  @override
  State<ViewGroupsScreen> createState() => _ViewGroupsScreenState();
}

class _ViewGroupsScreenState extends State<ViewGroupsScreen> {
  
  @override
  void initState() {
    super.initState();
    // ✅ THE FIX: This forces the app to look for groups immediately when the screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final userId = authProvider.currentUser?.uid;
      
      if (userId != null) {
        context.read<GroupProvider>().listenToGroups(userId);
      } else {
        debugPrint("USER ERROR >> No logged in user found!");
      }
    });
  }

  // ================================================================
  // GROUP AVATAR BUILDER (WEB SAFE)
  // ================================================================


  // ================================================================
  // UI
  // ================================================================
  @override
  Widget build(BuildContext context) {
    // ✅ LOGIC: Listen to real-time group updates
    final groupProvider = context.watch<GroupProvider>();
    final List<GroupEntity> groups = groupProvider.groups;

    return Scaffold(
      body: Background(
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(height: 15),
              BackButtonRound(),
              HeaderBrandLarge(centered: true),
              SizedBox(height: 10),

              Text(
                "Your Groups",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0A4A6A),
                ),
              ),
              SizedBox(height: 20),

              // LOADING STATE
              if (groupProvider.isLoading && groups.isEmpty)
                 Expanded(
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF0A4A6A)),
                  ),
                ),

              // EMPTY STATE
              if (!groupProvider.isLoading && groups.isEmpty)
                Expanded(
                  child: Center(
                    child: Text(
                      "No groups created yet",
                      style: TextStyle(fontSize: 17, color: Colors.black54),
                    ),
                  ),
                ),

              // LIST OF GROUPS
              if (groups.isNotEmpty)
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    itemCount: groups.length,
                    itemBuilder: (context, index) {
                      final group = groups[index];

                      return GestureDetector(
                        onTap: () {
                          // ✅ LOGIC: Navigate using Entity
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => GroupDetailsScreen(group: group),
                            ),
                          );
                        },
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 160),
                          curve: Curves.easeOut,
                          margin: EdgeInsets.only(bottom: 20),
                          padding: EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 22,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(26),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 14,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  UniversalAvatar(
                                    radius: 26,
                                    imageUrl: group.image,
                                    name: group.name,
                                    fileImage: (group.image != null && group.image!.isNotEmpty && !kIsWeb && !group.image!.startsWith('http')) 
                                        ? File(group.image!) 
                                        : null,
                                  ),
                                  SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      group.name,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF0A4A6A),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: 12),

                              if (group.description.isNotEmpty)
                                Text(
                                  group.description,
                                  style: TextStyle(
                                    fontSize: 14,
                                    height: 1.4,
                                    color: Colors.black87,
                                  ),
                                ),

                              if (group.description.isNotEmpty)
                                SizedBox(height: 14),

                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Color(
                                        0xFF0A4A6A,
                                      ).withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.group,
                                      size: 20,
                                      color: Color(0xFF0A4A6A),
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    "${group.members.length} members",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF0A4A6A),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}