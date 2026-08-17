// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'dart:io';
import 'package:flutter/foundation.dart'; // ✅ For kIsWeb
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

// UI Widgets
import '../../widgets/background.dart';
import '../../utils/page_transition.dart'; 
import 'home_shell.dart'; // ✅ FIXED: Same Directory
// Utilities
import '../../widgets/universal_avatar.dart';

// BACKEND ARCHITECTURE IMPORTS
import '../../domain/entities/group_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/providers/group_provider.dart';
import '../../domain/providers/auth_provider.dart';
import '../../domain/providers/expense_provider.dart';
import '../../domain/services/pdf_export_service.dart';

class GroupSettingsScreen extends StatefulWidget {
  final GroupEntity group; 

  const GroupSettingsScreen({super.key, required this.group});

  @override
  State<GroupSettingsScreen> createState() => _GroupSettingsScreenState();
}

class _GroupSettingsScreenState extends State<GroupSettingsScreen> {
  late TextEditingController _nameController;

  String? _groupImagePath;
  final ImagePicker _picker = ImagePicker();

  bool notifExpenseAdded = true;
  bool notifExpenseUpdated = true;
  bool notifSettled = true;

  String selectedSplit = "Equal";

  // ===========================================================================
  // LIFECYCLE
  // ===========================================================================

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.group.name);
    _groupImagePath = widget.group.image;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String _capitalize(String name) {
    if (name.isEmpty) return name;
    return name[0].toUpperCase() + name.substring(1).toLowerCase();
  }


  //Safe Group Update
  GroupEntity _updateGroupEntity({String? name, String? image, List<GroupMember>? members}) {
    return GroupEntity(
      id: widget.group.id,
      name: name ?? widget.group.name,
      description: widget.group.description,
      currency: widget.group.currency,
      inviteCode: widget.group.inviteCode,
      image: image ?? widget.group.image,
      createdAt: widget.group.createdAt,
      members: members ?? widget.group.members,
    );
  }

  // ===========================================================================
  // LOGIC: BALANCE CHECKER (REFACTORED)
  // ===========================================================================

  bool _hasOutstandingBalance(String userId) {
    // DRY Principle: Use the central logic from Provider
    final debts = context.read<ExpenseProvider>().calculateDebts(widget.group.members);
    
    // Check if user is involved in any settlement
    return debts.any((s) => s.fromUid == userId || s.toUid == userId);
  }

  //Check if ANYONE in the group has a balance (For Deletion)
  bool _isGroupFullySettled() {
    final debts = context.read<ExpenseProvider>().calculateDebts(widget.group.members);
    return debts.isEmpty;
  }

  // ===========================================================================
  // FEATURE: CHANGE PICTURE
  // ===========================================================================

  Future<void> _pickImage(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(source: source, imageQuality: 80);
    if (picked == null) return;

    // Show loading indicator or optimistic update (optional)
    setState(() {
      // Temporary show local path while uploading
      _groupImagePath = picked.path; 
    });

    String? uploadedUrl;
    final groupProvider = context.read<GroupProvider>();

    try {
      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        uploadedUrl = await groupProvider.uploadGroupImageWeb(bytes, widget.group.id);
      } else {
        uploadedUrl = await groupProvider.uploadGroupImage(File(picked.path), widget.group.id);
      }

      if (uploadedUrl != null) {
        // ✅ Success: Update the group with the PERMANENT URL
        // OPTIMIZATION: Keep showing the local path (_groupImagePath is already picked.path) for immediate feedback.
        // We only send the remote URL to the backend.
        // setState(() => _groupImagePath = uploadedUrl); 
        
        final updatedGroup = _updateGroupEntity(image: uploadedUrl);
        await groupProvider.updateGroup(updatedGroup);

        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Group picture updated!"), backgroundColor: Colors.green));
        }
      } else {
        // Failed
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(groupProvider.errorMessage ?? "Upload failed"), backgroundColor: Colors.red));
           // Revert to original if failed
           setState(() => _groupImagePath = widget.group.image);
        }
      }
    } catch (e) {
      if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
      }
    }
  }

  void _openChangePictureSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            const Text("Change Group Picture", style: TextStyle(color: Color(0xFF0A4A6A), fontSize: 17, fontWeight: FontWeight.bold)),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF0A4A6A)),
              title: const Text("Choose from Gallery"),
              onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF0A4A6A)),
              title: const Text("Take Photo"),
              onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); },
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // FEATURE: EDIT NAME
  // ===========================================================================

  void _openEditNameDialog() {
    _nameController.text = widget.group.name;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Group Name"),
        content: TextField(controller: _nameController, decoration: const InputDecoration(hintText: "Enter new name")),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            child: const Text("Save"),
            onPressed: () async {
              final rawName = _nameController.text.trim();
              if (rawName.isEmpty || rawName.length < 2) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Name must be at least 2 characters.")));
                return;
              }
              final name = _capitalize(rawName);
              final updatedGroup = _updateGroupEntity(name: name);
              final success = await context.read<GroupProvider>().updateGroup(updatedGroup);
              if (success) {
                setState(() {}); 
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // FEATURE: MANAGE MEMBERS
  // ===========================================================================

  void _openManageMembers() {
    List<GroupMember> currentMembers = List.from(widget.group.members);
    final currentUser = context.read<AuthProvider>().currentUser;
    final groupProvider = context.read<GroupProvider>();
    
    final bool isAdmin = currentMembers.any(
      (m) => m.uid == currentUser?.uid && (m.role == 'admin' || m.role == 'owner'),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      backgroundColor: Colors.white,
      builder: (ctx) {
        TextEditingController emailController = TextEditingController();
        bool isAdding = false;
        bool isSaving = false;

        return StatefulBuilder(
          builder: (ctx, setSheet) {
            
            Future<void> saveListChanges() async {
              setSheet(() => isSaving = true); 
              try {
                final updatedGroup = _updateGroupEntity(members: currentMembers);
                final success = await groupProvider.updateGroup(updatedGroup);
                if (!success) throw Exception("Provider returned failure");
                if (mounted) setState(() {});
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to save: $e"), backgroundColor: Colors.red));
              } finally {
                setSheet(() => isSaving = false); 
              }
            }

            Future<void> addMemberByEmail() async {
              final email = emailController.text.trim();
              if (email.isEmpty || !email.contains('@')) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter a valid email.")));
                return;
              }

              if (currentMembers.any((m) => m.email.toLowerCase() == email.toLowerCase())) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("User is already in this group.")));
                return;
              }

              setSheet(() => isAdding = true);

              try {
                final UserEntity? foundUser = await context.read<AuthProvider>().findUserByEmail(email);

                if (foundUser != null) {
                  final success = await groupProvider.inviteMemberByEmail(widget.group.id, email);

                  if (success) {
                    final newMember = GroupMember.create(
                      uid: foundUser.uid,
                      name: foundUser.name,
                      email: foundUser.email,
                      role: GroupMember.roleMember,
                      balance: 0.0,
                      profilePictureUrl: foundUser.profilePictureUrl,
                    );

                    currentMembers.add(newMember);
                    emailController.clear();
                    
                    if (mounted) setState(() {});
                    
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Member added successfully!"), backgroundColor: Colors.green));
                  } else {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(groupProvider.errorMessage ?? "Failed to add member"), backgroundColor: Colors.red));
                  }
                } else {
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("User not found.")));
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
              } finally {
                setSheet(() => isAdding = false);
              }
            }

            void removeMember(int index) {
              final memberToRemove = currentMembers[index];
              if (_hasOutstandingBalance(memberToRemove.uid)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Cannot remove ${memberToRemove.name}. They have outstanding debts."), backgroundColor: Colors.red),
                );
                return; 
              }
              currentMembers.removeAt(index);
              saveListChanges(); 
            }

            void toggleAdmin(int index) {
              final m = currentMembers[index];
              final newRole = m.role == GroupMember.roleAdmin ? GroupMember.roleMember : GroupMember.roleAdmin;
              
              final updatedMember = GroupMember.create(
                uid: m.uid,
                name: m.name,
                email: m.email,
                profilePictureUrl: m.profilePictureUrl,
                balance: m.balance,
                role: newRole,
              );

              currentMembers[index] = updatedMember;
              saveListChanges(); 
            }

            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.75,
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(20))),
                    const SizedBox(height: 20),
                    const Text("Manage Members", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0A4A6A))),
                    
                    if (isSaving || isAdding) 
                      Padding(padding: const EdgeInsets.only(top: 10), child: LinearProgressIndicator(color: Color(0xFF0A4A6A), backgroundColor: Colors.black12)),

                    const SizedBox(height: 18),
                    
                    if (isAdmin)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18.0),
                        child: Row(
                          children: [
                            Expanded(child: TextField(controller: emailController, decoration: const InputDecoration(hintText: "Enter user email", prefixIcon: Icon(Icons.email_outlined, size: 20)))),
                            const SizedBox(width: 10),
                            IconButton(onPressed: (isSaving || isAdding) ? null : addMemberByEmail, icon: const Icon(Icons.person_add, color: Color(0xFF0A4A6A))),
                          ],
                        ),
                      ),

                    if (isAdmin) const SizedBox(height: 20),

                    Expanded(
                      child: ListView.builder(
                        itemCount: currentMembers.length,
                        itemBuilder: (ctx, i) {
                          final m = currentMembers[i];
                          final isMe = m.uid == currentUser?.uid;

                          return ListTile(
                            leading: UniversalAvatar(
                              radius: 18,
                              imageUrl: m.profilePictureUrl,
                              name: m.name,
                            ),
                            title: Text(
                              m.name + (isMe ? " (Me)" : ""), 
                              style: TextStyle(
                                fontWeight: isMe ? FontWeight.bold : FontWeight.normal,
                                color: isMe ? const Color(0xFF0A4A6A) : Colors.black87
                              )
                            ),
                            subtitle: Text(m.role, style: TextStyle(color: (m.role == "admin" || m.role == "owner") ? Colors.green : Colors.black54)),
                            
                            trailing: (isAdmin && !isMe)
                              ? PopupMenuButton<String>(
                                  icon: const Icon(Icons.more_vert),
                                  enabled: !isSaving,
                                  onSelected: (value) {
                                    if (value == 'remove') {removeMember(i);}
                                    else if (value == 'toggle_admin') {toggleAdmin(i);}
                                  },
                                  itemBuilder: (context) => [
                                    PopupMenuItem(value: 'toggle_admin', child: Text(m.role == 'admin' ? "Remove Admin" : "Make Admin")),
                                    const PopupMenuItem(value: 'remove', child: Text("Remove Member", style: TextStyle(color: Colors.red))),
                                  ],
                                )
                              : null,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ===========================================================================
  // FEATURE: LEAVE / DELETE GROUP
  // ===========================================================================

  Future<void> _leaveGroup() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final expenseProvider = context.read<ExpenseProvider>();
    final expenses = expenseProvider.expenses;

    final errorMessage = await context.read<GroupProvider>().leaveGroupSafe(
      groupId: widget.group.id,
      userId: user.uid,
      currentExpenses: expenses,
    );

    if (errorMessage == null) {
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        ModernPageTransition(page: HomeShell()), // ✅ FIXED: Removed const
        (route) => false, 
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage), backgroundColor: Colors.red));
    }
  }

  // Safer Delete Logic
  Future<void> _deleteGroup() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    // 1.PERMISSION CHECK
    try {
      final me = widget.group.members.firstWhere((m) => m.uid == user.uid);
      if (me.role != 'admin' && me.role != 'owner') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Only Admins or Owners can delete the group."), backgroundColor: Colors.red),
        );
        return;
      }
    } catch (e) {
      return; 
    }

    // 2.BALANCE CHECK
    if (!_isGroupFullySettled()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cannot delete group. Balances are not settled yet!"), backgroundColor: Colors.red, duration: Duration(seconds: 3)),
      );
      return;
    }

    // CONFIRMATION DIALOG
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Group?"),
        content: const Text("This action cannot be undone. All expenses and history will be lost forever."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true), 
            child: const Text("Delete", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // EXECUTE DELETION
    final success = await context.read<GroupProvider>().deleteGroup(widget.group.id, user.uid);
    
    if (success) {
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        ModernPageTransition(page: HomeShell()), // ✅ FIXED: Removed const
        (route) => false,
      );
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Group deleted successfully.")));
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Failed to delete group."), backgroundColor: Colors.red));
    }
  }

  // ===========================================================================
  // UI HELPERS
  // ===========================================================================

  Widget _divider() => Container(margin: const EdgeInsets.symmetric(vertical: 10), height: 1, color: Colors.black12);

  Widget _sectionTitle(String text) => Align(alignment: Alignment.centerLeft, child: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF0A4A6A))));

  //Updated to use 'withValues'
  Widget _card({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.97), borderRadius: BorderRadius.circular(14)),
      child: Column(children: children),
    );
  }

  Widget _settingTile({required IconData icon, required String title, required Function() onTap, Color color = const Color(0xFF0A4A6A)}) {
    return GestureDetector(
      onTap: onTap,
      child: Row(children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 14),
        Expanded(child: Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: color))),
        const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black26),
      ]),
    );
  }

  Widget _radioOption(String value) {
    return GestureDetector(
      onTap: () => setState(() => selectedSplit = value),
      child: Row(children: [
        Radio(value: value, groupValue: selectedSplit, onChanged: (v) => setState(() => selectedSplit = v.toString()), activeColor: const Color(0xFF0A4A6A)),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF0A4A6A))),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Background(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
            child: Column(
              children: [
                _sectionTitle("Group Info"),
                _card(
                  children: [
                    GestureDetector(
                      onTap: _openChangePictureSheet,
                      child: Row(
                        children: [
                          UniversalAvatar(
                            radius: 24,
                            imageUrl: _groupImagePath,
                            fileImage: (_groupImagePath != null && _groupImagePath!.isNotEmpty && !_groupImagePath!.startsWith('http')) 
                                ? File(_groupImagePath!) 
                                : null,
                          ),
                          const SizedBox(width: 14),
                          const Expanded(child: Text("Change Group Picture", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF0A4A6A)))),
                          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black26),
                        ],
                      ),
                    ),
                    _divider(),
                    _settingTile(icon: Icons.edit, title: "Edit Group Name", onTap: _openEditNameDialog),
                  ],
                ),

                const SizedBox(height: 25),
                _sectionTitle("Members"),
                _card(children: [_settingTile(icon: Icons.group, title: "Manage Members (${widget.group.members.length})", onTap: _openManageMembers)]),

                const SizedBox(height: 25),
                _sectionTitle("Default Split Method"),
                _card(children: [_radioOption("Equal"), _divider(), _radioOption("Percentage"), _divider(), _radioOption("Shares")]),

                const SizedBox(height: 25),
                _sectionTitle("Notifications"),
                _card(children: [
                  Row(children: [const Expanded(child: Text("New expense added", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500))), Switch(value: notifExpenseAdded, onChanged: (v) => setState(() => notifExpenseAdded = v), activeColor: const Color(0xFF0A4A6A))]),
                  _divider(),
                  Row(children: [const Expanded(child: Text("Expense updated", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500))), Switch(value: notifExpenseUpdated, onChanged: (v) => setState(() => notifExpenseUpdated = v), activeColor: const Color(0xFF0A4A6A))]),
                ]),

                const SizedBox(height: 25),
                _sectionTitle("Export"),
                _card(children: [
                  _settingTile(
                    icon: Icons.picture_as_pdf, 
                    title: "Export Summary (PDF)", 
                    onTap: () async {
                      // 1. Get Provider Data
                      final expenseProv = context.read<ExpenseProvider>();
                      if (expenseProv.expenses.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("No expenses to export yet.")));
                        return;
                      }

                      final authProv = context.read<AuthProvider>();
                      if (authProv.currentUser == null) return;

                      // 2. Show Choice Dialog
                      final isFullReport = await showDialog<bool>(
                        context: context, 
                        builder: (ctx) => AlertDialog(
                          title: const Text("Export Report"),
                          content: const Text("Choose the type of report you want to generate."),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false), // Personal
                              child: const Text("Personal Summary"),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(ctx, true), // Full
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0A4A6A)),
                              child: const Text("Full Group Report"),
                            ),
                          ],
                        )
                      );

                      if (isFullReport == null) return; // Cancelled

                      // 3. Calculate Debts
                      final debts = expenseProv.calculateDebts(widget.group.members);

                      // 4. Generate & Share
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Generating ${isFullReport ? 'Full' : 'Personal'} Report..."), duration: Duration(seconds: 1)),
                      );

                      await PdfExportService.generateAndShareReport(
                        group: widget.group,
                        expenses: expenseProv.expenses,
                        outstandingSettlements: debts,
                        currentUserId: authProv.currentUser!.uid,
                        isFullReport: isFullReport,
                      );
                    }
                  )
                ]), 

                const SizedBox(height: 25),
                _sectionTitle("Danger Zone"),
                _card(children: [
                  _settingTile(icon: Icons.logout, title: "Leave Group", onTap: _leaveGroup, color: Colors.red),
                  _divider(),
                  _settingTile(icon: Icons.delete_forever, title: "Delete Group", onTap: _deleteGroup, color: Colors.red),
                ]),
                const SizedBox(height: 50),
              ],
            ),
          ),
        ),
      ),
    );
  }
}