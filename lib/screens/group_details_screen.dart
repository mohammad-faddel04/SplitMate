// ignore_for_file: prefer_const_constructors, deprecated_member_use, use_build_context_synchronously

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../widgets/universal_avatar.dart';

import '../widgets/background.dart';
import 'group_settings_screen.dart';
import 'group_image_view_screen.dart';
import 'add_expense_screen.dart';
import 'balances_tab.dart'; // ✅ This imports your new advanced Balance Tab

// ✅ ARCHITECTURE: Only Entities and Providers are imported.
import '../../domain/entities/group_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/providers/expense_provider.dart';
import '../../domain/providers/chat_provider.dart';
import '../../domain/providers/auth_provider.dart';
import '../../domain/providers/group_provider.dart';

class GroupDetailsScreen extends StatefulWidget {
  final GroupEntity group;

  const GroupDetailsScreen({super.key, required this.group});

  @override
  State<GroupDetailsScreen> createState() => _GroupDetailsScreenState();
}

class _GroupDetailsScreenState extends State<GroupDetailsScreen> {
  int currentTab = 0;
  
  // Chat Controllers
  final TextEditingController _messageController = TextEditingController();
  bool _isComposing = false;
  MessageEntity? replyingTo; 

  // ================================================================
  // LIFECYCLE METHODS
  // ================================================================

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final expenseProvider = Provider.of<ExpenseProvider>(context, listen: false);
        final chatProvider = Provider.of<ChatProvider>(context, listen: false);
        
        expenseProvider.listenToExpenses(widget.group.id);
        chatProvider.listenToMessages(widget.group.id);
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  String _formatTimestamp(DateTime date) {
    return DateFormat('MMM d, h:mm a').format(date);
  }

  // ================================================================
  // MAIN UI BUILD
  // ================================================================

  @override
  Widget build(BuildContext context) {
    // ✅ REACTIVITY: Listen to the provider to get the latest group updates (Image, Name, etc.)
    final groupProvider = context.watch<GroupProvider>();
    final currentGroup = groupProvider.groups.firstWhere(
      (g) => g.id == widget.group.id,
      orElse: () {
          debugPrint("DEBUG: Group not found in provider list. Using widget.group. List size: ${groupProvider.groups.length}");
          return widget.group;
      },
    );

    debugPrint("DEBUG: GroupDetailsScreen Build. GroupID: ${currentGroup.id}, Name: ${currentGroup.name}");
    debugPrint("DEBUG: Image URL: ${currentGroup.image}");

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Background(
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(height: 10),

              // --- HEADER (Back Button + Group Info) ---
              _buildHeader(currentGroup),

              SizedBox(height: 12),

              // --- TABS (Chat | Spend | Balances | Settings) ---
              _buildTabs(),

              SizedBox(height: 8),

              // --- MAIN CONTENT (Animated Switcher) ---
              Expanded(
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: 250),
                  child: _getTabContent(currentGroup),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================================================================
  // UI COMPONENTS (Header & Tabs)
  // ================================================================

  Widget _buildHeader(GroupEntity group) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              height: 42, width: 42,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))],
              ),
              child: Icon(Icons.arrow_back, color: Color(0xFF0A4A6A)),
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.96),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group.name,
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0A4A6A)),
                        ),
                        SizedBox(height: 2),
                        Text("${group.members.length} members", style: TextStyle(fontSize: 12, color: Colors.black87)),
                      ],
                    ),
                  ),
                  SizedBox(width: 10),
                  GestureDetector(
                    onTap: () {
                      if (group.image != null && group.image!.isNotEmpty) {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => GroupImageViewScreen(imagePath: group.image!),
                        ));
                      }
                    },
                    child: UniversalAvatar(
                      radius: 18,
                      name: group.name,
                      imageUrl: (group.image != null && group.image!.startsWith('http')) ? group.image : null,
                      fileImage: (group.image != null && group.image!.isNotEmpty && !group.image!.startsWith('http')) 
                          ? File(group.image!) 
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.8),
          borderRadius: BorderRadius.circular(50),
        ),
        child: Row(
          children: [
            Expanded(child: _tabButton("Chat", 0)),
            SizedBox(width: 8),
            Expanded(child: _tabButton("Spend", 1)),
            SizedBox(width: 8),
            Expanded(child: _tabButton("Balances", 2)),
            SizedBox(width: 8),
            Expanded(child: _tabButton("Settings", 3)),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(String title, int index) {
    final bool isSelected = currentTab == index;
    return GestureDetector(
      onTap: () => setState(() => currentTab = index),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF0A4A6A) : Colors.transparent,
          borderRadius: BorderRadius.circular(40),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.white : Color(0xFF0A4A6A),
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _getTabContent(GroupEntity group) {
    switch (currentTab) {
      case 0: return _buildChatTab(group);
      case 1: return _buildSpendTab(group);
      case 2: return BalancesTab(group: group); 
      case 3: return GroupSettingsScreen(group: group);
      default: return SizedBox.shrink();
    }
  }

  // ================================================================
  // 1️⃣ CHAT TAB
  // ================================================================

  Widget _buildChatTab(GroupEntity group) {
    final chatProvider = context.watch<ChatProvider>();
    final myId = context.read<AuthProvider>().currentUser?.uid;
    final messages = chatProvider.messages;

    return Column(
      children: [
        Expanded(
          child: messages.isEmpty
              ? Center(child: Text("No messages yet. Say hi! 👋", style: TextStyle(color: Color(0xFF0A4A6A))))
              : ListView.builder(
                  reverse: true,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMe = msg.senderId == myId;
                    return _buildMessageBubble(msg, isMe, messages, group);
                  },
                ),
        ),
        SafeArea(top: false, child: _buildMessageInput(group)),
      ],
    );
  }
  
  Widget _buildMessageInput(GroupEntity group) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 180),
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(_isComposing || replyingTo != null ? 0.14 : 0.08), blurRadius: _isComposing || replyingTo != null ? 10 : 6, offset: Offset(0, -2))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (replyingTo != null) _buildReplyPreview(),
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.mic_none, color: Color(0xFF0A4A6A)), 
                onPressed: () {
                   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Audio recording coming soon"), duration: Duration(milliseconds: 800)));
                }
              ),
              Expanded(
                child: TextField(
                  controller: _messageController,
                  onChanged: (val) => setState(() => _isComposing = val.trim().isNotEmpty),
                  decoration: InputDecoration(
                    hintText: "Type a message...",
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                ),
              ),
              SizedBox(width: 10),
              GestureDetector(
                onTap: _isComposing ? () => _handleSendMessage(group) : null,
                child: CircleAvatar(radius: 24, backgroundColor: _isComposing ? Color(0xFF0A4A6A) : Colors.grey, child: Icon(Icons.send, color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _handleSendMessage(GroupEntity group) {
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      context.read<ChatProvider>().sendMessage(
        group.id, _messageController.text.trim(), user.uid, user.name, replyToId: replyingTo?.id,
      );
      _messageController.clear();
      setState(() { _isComposing = false; replyingTo = null; });
    }
  }

  // --- Helper Widgets for Chat ---

  Widget _buildReplyPreview() {
    return Container(
      margin: EdgeInsets.only(bottom: 6),
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Color(0xFF0A4A6A).withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(width: 4, height: 38, decoration: BoxDecoration(color: Color(0xFF0A4A6A), borderRadius: BorderRadius.circular(12))),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Replying to ${replyingTo?.senderName ?? "Someone"}", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF0A4A6A))),
                SizedBox(height: 2),
                Text(replyingTo?.text ?? "", maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: Colors.black87)),
              ],
            ),
          ),
          IconButton(onPressed: () => setState(() => replyingTo = null), icon: Icon(Icons.close, size: 18)),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(MessageEntity msg, bool isMe, List<MessageEntity> allMessages, GroupEntity group) {
    MessageEntity? replyMsg;
    if (msg.replyToId != null) {
      try { replyMsg = allMessages.firstWhere((m) => m.id == msg.replyToId); } catch (_) {}
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4, horizontal: 6),
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              if (!isMe) _buildAvatar(msg.senderId, group: group, isMe: false),
              Flexible(
                child: GestureDetector(
                  onHorizontalDragEnd: (details) {
                    if (details.primaryVelocity != null && details.primaryVelocity!.abs() > 250) setState(() => replyingTo = msg);
                  },
                  onDoubleTap: () => _toggleReaction(msg, "❤️", group),
                  onLongPress: () => _showMessageOptions(msg, isMe, group),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        margin: EdgeInsets.only(left: isMe ? 0 : 4, right: isMe ? 4 : 0, bottom: 8),
                        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isMe ? Color(0xFF0A4A6A) : Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 2, offset: Offset(0, 1))],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (replyMsg != null)
                              Container(
                                margin: EdgeInsets.only(bottom: 6),
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(replyMsg.senderName, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isMe ? Colors.white70 : Color(0xFF0A4A6A))),
                                    Text(replyMsg.text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: isMe ? Colors.white70 : Colors.black87)),
                                  ],
                                ),
                              ),
                            Text(msg.text, style: TextStyle(color: isMe ? Colors.white : Colors.black87, fontSize: 15)),
                            SizedBox(height: 4),
                            Text(_formatTimestamp(msg.timestamp), style: TextStyle(fontSize: 9, color: isMe ? Colors.white70 : Colors.black38)),
                          ],
                        ),
                      ),
                      _buildReactionPill(msg, isMe),
                    ],
                  ),
                ),
              ),
              if (isMe) _buildAvatar(msg.senderId, group: group, isMe: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(String senderId, {required GroupEntity group, required bool isMe}) {
    String? imageUrl;
    String name = "User";
    try { 
      final member = group.members.firstWhere((m) => m.uid == senderId); 
      imageUrl = member.profilePictureUrl; 
      name = member.name;
    } catch (_) {}
    
    return UniversalAvatar(
      radius: 16, 
      imageUrl: imageUrl,
      name: name,
    );
  }

  Widget _buildReactionPill(MessageEntity msg, bool isMe) {
    if (msg.reactions.isEmpty) return SizedBox.shrink();
    final display = msg.reactions.entries.where((e) => e.value.isNotEmpty).map((e) => "${e.key} ${e.value.length}").join("  ");
    if (display.isEmpty) return SizedBox.shrink();
    return Positioned(
      bottom: -12, right: isMe ? 0 : null, left: isMe ? null : 0,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))]),
        child: Text(display, style: TextStyle(fontSize: 11.5)),
      ),
    );
  }

  void _showMessageOptions(MessageEntity msg, bool isMe, GroupEntity group) {
    showModalBottomSheet(
      context: context, backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: Text("😀", style: TextStyle(fontSize: 22)), title: Text("React"), onTap: () { Navigator.pop(context); _openReactionPicker(msg, group); }),
            if (isMe) ListTile(leading: Icon(Icons.edit, color: Colors.blueAccent), title: Text("Edit message"), onTap: () { Navigator.pop(context); _editMessage(msg, group); }),
            ListTile(leading: Icon(Icons.delete, color: Colors.redAccent), title: Text("Delete message"), onTap: () { Navigator.pop(context); context.read<ChatProvider>().deleteMessage(group.id, msg.id); }),
          ],
        );
      },
    );
  }

  void _openReactionPicker(MessageEntity msg, GroupEntity group) {
    showModalBottomSheet(
      context: context, backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) {
        return SizedBox(
          height: 80,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ["❤️", "😂", "👍", "😮", "😢"].map((emoji) {
              return GestureDetector(onTap: () { Navigator.pop(context); _toggleReaction(msg, emoji, group); }, child: Text(emoji, style: TextStyle(fontSize: 26)));
            }).toList(),
          ),
        );
      },
    );
  }

  void _toggleReaction(MessageEntity msg, String emoji, GroupEntity group) {
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) context.read<ChatProvider>().toggleReaction(group.id, msg.id, user.uid, emoji);
  }

  Future<void> _editMessage(MessageEntity msg, GroupEntity group) async {
    final controller = TextEditingController(text: msg.text);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Edit message"), content: TextField(controller: controller),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Cancel")), TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: Text("Save"))],
      ),
    );
    if (result != null && result.isNotEmpty) context.read<ChatProvider>().editMessage(group.id, msg.id, result);
  }

  // ================================================================
  // 2️⃣ SPEND TAB
  // ================================================================

  Widget _buildSpendTab(GroupEntity group) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, child) {
        final expenses = provider.expenses;
        final myId = context.read<AuthProvider>().currentUser?.uid;
        // Security check for Admin/Owner actions
        final bool isAdminOrOwner = group.members.any((m) => m.uid == myId && (m.role == 'admin' || m.role == 'owner'));

        return Column(
          children: [
            Expanded(
              child: expenses.isEmpty
                  ? Center(child: Text("No expenses yet", style: TextStyle(fontSize: 16, color: Color(0xFF0A4A6A))))
                  : ListView.builder(
                      padding: EdgeInsets.all(16),
                      itemCount: expenses.length,
                      itemBuilder: (context, index) {
                        final exp = expenses[index];
                        var payerName = "Someone";
                        try { payerName = group.members.firstWhere((m) => m.uid == exp.payerId).name; } catch (_) {}

                        return GestureDetector(
                          onTap: () => _showExpenseDetails(context, exp, group, payerName),
                          child: Container(
                            margin: EdgeInsets.only(bottom: 12),
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
                            ),
                            child: Row(
                              children: [
                                Text("${exp.categoryEmoji ?? '💳'} ", style: TextStyle(fontSize: 22)),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(exp.title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                                      SizedBox(height: 2),
                                      RichText(
                                        text: TextSpan(
                                          style: TextStyle(fontSize: 12, color: Colors.black54),
                                          children: [
                                            TextSpan(text: "${exp.amount.toStringAsFixed(2)} JOD • Paid by "),
                                            TextSpan(
                                              text: exp.payerId == myId ? "You" : payerName,
                                              style: TextStyle(
                                                fontWeight: exp.payerId == myId ? FontWeight.bold : FontWeight.normal,
                                                color: exp.payerId == myId ? Color(0xFF0A4A6A) : Colors.black54,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isAdminOrOwner)
                                  IconButton(
                                    icon: Icon(Icons.edit, color: Color(0xFF0A4A6A)),
                                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddExpenseScreen(group: group, existingExpense: exp))),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            if (isAdminOrOwner)
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF0A4A6A), padding: EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddExpenseScreen(group: group))),
                      child: Text("Add Expense", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _showExpenseDetails(BuildContext context, dynamic exp, GroupEntity group, String payerName) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
             children: [
                Text(exp.categoryEmoji ?? "💳", style: TextStyle(fontSize: 24)),
                SizedBox(width: 10),
                Expanded(child: Text(exp.title, style: TextStyle(fontWeight: FontWeight.bold))),
             ]
          ),
          content: Column(
             mainAxisSize: MainAxisSize.min,
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
                Text("Created on: ${_formatTimestamp(exp.date)}", style: TextStyle(fontSize: 12, color: Colors.grey)),
                SizedBox(height: 10),
                Text("Amount: ${exp.amount.toStringAsFixed(2)} JOD", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0A4A6A))),
                SizedBox(height: 10),
                Text("Paid by: $payerName", style: TextStyle(fontWeight: FontWeight.w500)),
                SizedBox(height: 5),
                Text("Split: ${exp.splitMethod}", style: TextStyle(fontStyle: FontStyle.italic)),
                SizedBox(height: 10),
                if (exp.note != null && exp.note!.isNotEmpty)
                   Container(
                     padding: EdgeInsets.all(8),
                     decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
                     child: Text("Note: ${exp.note}"),
                   ),
                SizedBox(height: 10),
                Text("Involved:", style: TextStyle(fontWeight: FontWeight.w600)),
                Wrap(
                   spacing: 6,
                   children: exp.splits.map<Widget>((s) {
                       String name = "Unknown";
                       try { name = group.members.firstWhere((m) => m.uid == s.userId).name; } catch (_) {}
                       return Chip(
                          label: Text("$name (${s.amountOwed.toStringAsFixed(2)} JOD)", style: TextStyle(fontSize: 11)), 
                          visualDensity: VisualDensity.compact,
                       );
                   }).toList(),
                )
             ]
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx), 
              child: Text("Close", style: TextStyle(color: Color(0xFF0A4A6A)))
            )
          ],
        ),
      );
  }
}