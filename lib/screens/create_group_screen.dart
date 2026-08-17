// ignore_for_file: prefer_const_constructors, deprecated_member_use, use_build_context_synchronously

import 'dart:math'; 
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';

import '../widgets/universal_avatar.dart';

import '../widgets/background.dart';
import '../widgets/header_brand_large.dart';
import '../widgets/back_button_round.dart';

// ✅ CLEAN ARCHITECTURE IMPORTS
import '../domain/entities/group_entity.dart';
import '../domain/entities/user_entity.dart'; // ✅ Needed for UserEntity
import '../domain/providers/group_provider.dart';
import '../domain/providers/auth_provider.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final TextEditingController groupName = TextEditingController();
  final TextEditingController description = TextEditingController();
  final TextEditingController memberController = TextEditingController();

  List<GroupMember> invitedMembers = []; 
  bool showSuccess = false;
  bool _isAddingMember = false; 

  // -------------------------------------------------------------
  // LOGIC: Invite Code
  // -------------------------------------------------------------
  String generateInviteCode() {
    const length = 10;
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; 
    final random = Random();
    return List.generate(length, (index) => chars[random.nextInt(chars.length)]).join();
  }

  // -------------------------------------------------------------
  // ✅ LOGIC: Add Member (Improved)
  // -------------------------------------------------------------
  Future<void> _addMemberByEmail() async {
    final email = memberController.text.trim();
    if (email.isEmpty) return;

    // Check if already invited
    if (invitedMembers.any((m) => m.email == email)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Member already added!")));
      return;
    }

    // Check if adding yourself
    final currentUser = context.read<AuthProvider>().currentUser;
    if (currentUser?.email == email) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("You are already the owner!")));
      return;
    }

    setState(() => _isAddingMember = true);

    try {
      final authProvider = context.read<AuthProvider>(); 
      
      // ✅ FIX: Get the Full User Entity
      final UserEntity? foundUser = await authProvider.findUserByEmail(email);

      if (foundUser != null) {
        final newMember = GroupMember.create(
          uid: foundUser.uid, 
          name: foundUser.name, // ✅ NOW WE USE THE REAL NAME!
          email: foundUser.email,
          role: GroupMember.roleMember,
          balance: 0.0, 
          profilePictureUrl: foundUser.profilePictureUrl, // ✅ AND THE REAL PICTURE!
        );

        setState(() {
          invitedMembers.add(newMember);
          memberController.clear();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("User not found. Ask them to sign up first!"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error searching user.")));
    } finally {
      if (mounted) setState(() => _isAddingMember = false);
    }
  }

  // -------------------------------------------------------------
  // CONTACT PICKER
  // -------------------------------------------------------------
  Future<void> pickContact() async {
    var status = await Permission.contacts.request();
    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Contacts permission is required")));
      return;
    }

    final contact = await FlutterContacts.openExternalPick();
    if (contact != null) {
      // NOTE: Most contacts don't have emails stored, but if they do, we could use it.
      // For now, we just fill the name/email field to help the user type it.
      if (contact.displayName.isNotEmpty) {
        memberController.text = contact.displayName; 
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Please replace this with their registered Email.")));
      }
    }
  }

  // -------------------------------------------------------------
  // UI
  // -------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final groupProvider = Provider.of<GroupProvider>(context);

    return Scaffold(
      body: Background(
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      children: const [
                        SizedBox(height: 15),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: BackButtonRound(),
                        ),
                        HeaderBrandLarge(centered: true),
                        SizedBox(height: 10),
                        Text(
                          "Create Group",
                          style: TextStyle(
                            fontSize: 22,
                            color: Color(0xFF0A4A6A),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 20),
                      ],
                    ),
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        children: [
                          // WHITE CARD
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.95),
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 12,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                // GROUP NAME
                                TextField(
                                  controller: groupName,
                                  decoration: InputDecoration(
                                    labelText: "Group Name",
                                    prefixIcon: Icon(Icons.group),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                                  ),
                                ),
                                SizedBox(height: 20),

                                // DESCRIPTION
                                TextField(
                                  controller: description,
                                  maxLines: 2,
                                  decoration: InputDecoration(
                                    labelText: "Description (Optional)",
                                    prefixIcon: Icon(Icons.description),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                                  ),
                                ),
                                SizedBox(height: 20),

                                // ADD MEMBERS INPUT
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: memberController,
                                        decoration: InputDecoration(
                                          hintText: "Add member email...",
                                          filled: true,
                                          fillColor: Colors.white,
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 10),

                                    // Add Button
                                    ElevatedButton(
                                      onPressed: _isAddingMember ? null : _addMemberByEmail,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Color(0xFF0A4A6A),
                                        padding: EdgeInsets.all(14),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                      ),
                                      child: _isAddingMember 
                                        ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                        : Icon(Icons.add, color: Colors.white),
                                    ),

                                    SizedBox(width: 10),

                                    // Contacts Button
                                    ElevatedButton(
                                      onPressed: pickContact,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        padding: EdgeInsets.all(14),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                      ),
                                      child: Icon(Icons.contacts, color: Colors.white),
                                    ),
                                  ],
                                ),

                                SizedBox(height: 16),

                                // SHOW MEMBERS LIST (Updated UI)
                                if (invitedMembers.isNotEmpty)
                                  Container(
                                    padding: EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: Colors.grey.shade300),
                                    ),
                                    child: Column(
                                      children: invitedMembers.map((m) {
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 4),
                                          child: Row(
                                            children: [
                                              // ✅ Show Real Avatar if available
                                              UniversalAvatar(
                                                radius: 16,
                                                imageUrl: m.profilePictureUrl,
                                                name: m.name,
                                              ),
                                              SizedBox(width: 10),
                                              
                                              // ✅ Show Real Name & Email
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      m.name, 
                                                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF0A4A6A)),
                                                    ),
                                                    Text(
                                                      m.email, 
                                                      style: TextStyle(fontSize: 12, color: Colors.grey),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              
                                              GestureDetector(
                                                onTap: () => setState(() => invitedMembers.remove(m)),
                                                child: Icon(Icons.close, color: Colors.red),
                                              ),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),

                                SizedBox(height: 30),

                                // CREATE BUTTON
                                ElevatedButton(
                                  onPressed: () async {
                                    // 1. Basic Validation
                                    if (groupName.text.trim().isEmpty) {
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Please enter a group name."), backgroundColor: Colors.red));
                                      return;
                                    }

                                    // 2. Get Current User (The Owner)
                                    final authProvider = context.read<AuthProvider>();
                                    final user = authProvider.currentUser;

                                    if (user == null) {
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("User not logged in"), backgroundColor: Colors.red));
                                      return;
                                    }

                                    // 3. Create 'Owner' Member Object
                                    final myMemberProfile = GroupMember.create(
                                      uid: user.uid,
                                      name: user.name,
                                      email: user.email,
                                      profilePictureUrl: user.profilePictureUrl, 
                                      role: GroupMember.roleOwner, 
                                      balance: 0.0,
                                    );

                                    // 4. Create Group Object
                                    final newGroup = GroupEntity(
                                      id: '',
                                      name: groupName.text.trim(),
                                      description: description.text.trim(),
                                      inviteCode: generateInviteCode(), 
                                      currency: 'JOD',
                                      image: '',
                                      createdAt: DateTime.now(),
                                      members: [
                                        myMemberProfile, // Owner
                                        ...invitedMembers, // Real Invited Users
                                      ],
                                    );

                                    // 5. Send to Backend
                                    final success = await groupProvider.createGroup(newGroup);

                                    if (success) {
                                      setState(() => showSuccess = true);
                                      await Future.delayed(Duration(seconds: 1));
                                      if (!mounted) return;
                                      Navigator.pop(context);
                                    } else {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(groupProvider.errorMessage ?? "Error creating group"), backgroundColor: Colors.red),
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Color(0xFF0A4A6A),
                                    padding: EdgeInsets.symmetric(horizontal: 60, vertical: 16),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  ),
                                  child: groupProvider.isLoading
                                      ? CircularProgressIndicator(color: Colors.white)
                                      : Text("Create Group", style: TextStyle(fontSize: 18, color: Colors.white)),
                                ),

                                SizedBox(height: 80),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              if (showSuccess)
                Center(
                  child: Icon(Icons.check_circle, size: 120, color: Colors.green),
                ),
            ],
          ),
        ),
      ),
    );
  }
}