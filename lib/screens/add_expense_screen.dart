// ignore_for_file: prefer_const_constructors, use_build_context_synchronously, deprecated_member_use

import 'package:flutter/material.dart' hide Split; 
import 'package:provider/provider.dart';

import '../../domain/entities/group_entity.dart';
import '../../domain/entities/expense_entity.dart';
import '../../domain/providers/expense_provider.dart';
import '../../domain/providers/auth_provider.dart';

// ✅ IMPROVEMENT: Centralized Constants
class AppColors {
  static const primary = Color(0xFF0A4A6A);
}

class AddExpenseScreen extends StatefulWidget {
  final GroupEntity group; 
  final ExpenseEntity? existingExpense;

  const AddExpenseScreen({
    super.key,
    required this.group,
    this.existingExpense,
  });

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();

  // Input Controllers
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  // State Variables
  String? _selectedPayerId; // ✅ FIX: Renamed to ID to be clear we store UID
  String _selectedSplit = "Equal";
  String _selectedCategoryId = "general";
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  // Split Logic Controllers
  final Map<String, double> _percentages = {};
  final Map<String, TextEditingController> _percentageCtrls = {};
  final Map<String, int> _shares = {};
  final Map<String, TextEditingController> _sharesCtrls = {};
  final Map<String, double> _exactAmounts = {};
  final Map<String, TextEditingController> _exactAmountsCtrls = {};

  final List<Map<String, dynamic>> _categories = const [
    {"id": "general", "label": "General", "emoji": "💳"},
    {"id": "food", "label": "Food", "emoji": "🍔"},
    {"id": "groceries", "label": "Groceries", "emoji": "🛒"},
    {"id": "transport", "label": "Transport", "emoji": "🚕"},
    {"id": "fun", "label": "Fun", "emoji": "🎉"},
    {"id": "home", "label": "Home", "emoji": "🏠"},
    {"id": "bills", "label": "Bills", "emoji": "💡"},
  ];

  bool get isEditing => widget.existingExpense != null;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    _titleController = TextEditingController(text: widget.existingExpense?.title ?? "");
    _amountController = TextEditingController(text: widget.existingExpense?.amount.toString() ?? "");
    _noteController = TextEditingController(text: widget.existingExpense?.note ?? ""); 

    if (widget.existingExpense != null) {
      // Capitalize first letter for dropdown match (equal -> Equal)
      String method = widget.existingExpense!.splitMethod;
      if (method == "exact amount") {
        _selectedSplit = "Exact Amount";
      } else {
        _selectedSplit = method[0].toUpperCase() + method.substring(1);
      }
      
      _selectedDate = widget.existingExpense!.date;
      
      if (widget.existingExpense!.categoryEmoji != null) {
         final cat = _categories.firstWhere(
           (c) => c['emoji'] == widget.existingExpense!.categoryEmoji,
           orElse: () => _categories.first
         );
         _selectedCategoryId = cat['id'];
      }
    }

    _setDefaultPayer();
    _initSplitControls();
  }

  // ✅ FIXED: Uses UIDs to prevent "Value not in list" crash
  void _setDefaultPayer() {
    final currentUser = context.read<AuthProvider>().currentUser;
    
    // Check if the group has members to avoid index error
    if (widget.group.members.isEmpty) return;

    if (widget.existingExpense != null) {
      // EDIT MODE: Try to keep original payer
      final originalPayerId = widget.existingExpense!.payerId;
      // Check if original payer is still in the group
      if (widget.group.members.any((m) => m.uid == originalPayerId)) {
        _selectedPayerId = originalPayerId;
      } else {
        _selectedPayerId = widget.group.members.first.uid; // Fallback
      }
    } else {
      // ADD MODE: Default to current user if they are in the group
      if (currentUser != null && widget.group.members.any((m) => m.uid == currentUser.uid)) {
        _selectedPayerId = currentUser.uid;
      } else {
        _selectedPayerId = widget.group.members.first.uid;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    for (var c in _percentageCtrls.values) {
      c.dispose();
    }
    for (var c in _sharesCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _initSplitControls() {
    for (var c in _percentageCtrls.values) {
      c.dispose();
    }
    for (var c in _sharesCtrls.values) {
      c.dispose();
    }
    _percentageCtrls.clear();
    _sharesCtrls.clear();
    _percentages.clear();
    _shares.clear();
    _exactAmounts.clear();
    for (var c in _exactAmountsCtrls.values) { c.dispose(); }
    _exactAmountsCtrls.clear();

    if (widget.group.members.isEmpty) return;

    if (_selectedSplit == "Percentage") {
      final double equalShare = 100.0 / widget.group.members.length;
      
      for (var m in widget.group.members) {
        _percentages[m.name] = equalShare; 
        _percentageCtrls[m.name] = TextEditingController(text: equalShare.toStringAsFixed(2));
      }
    } else if (_selectedSplit == "Shares") {
      for (var m in widget.group.members) {
        _shares[m.name] = 1;
        _sharesCtrls[m.name] = TextEditingController(text: "1");
      }
    } else if (_selectedSplit == "Exact Amount") {
       for (var m in widget.group.members) {
         _exactAmounts[m.name] = 0.0;
         _exactAmountsCtrls[m.name] = TextEditingController(text: "0.0");
       }
    }
  }

  String? _validateSplitInput() {
    if (_selectedSplit == "Percentage") {
      double sum = _percentages.values.fold(0, (sum, item) => sum + item);
      if ((sum - 100.0).abs() > 0.1) {
        return "Total percentages must equal 100%. Current: ${sum.toStringAsFixed(1)}%";
      }
    } else if (_selectedSplit == "Shares") {
      int total = _shares.values.fold(0, (sum, item) => sum + item);
      if (total < 1) {
        return "You must assign at least 1 share.";
      }
    } else if (_selectedSplit == "Exact Amount") {
      double sum = _exactAmounts.values.fold(0, (sum, item) => sum + item);
      double total = double.tryParse(_amountController.text) ?? 0.0;
      if ((sum - total).abs() > 0.01) {
         return "Total splits ($sum) must equal Expense Amount ($total)";
      }
    }
    return null;
  }

  List<Split> _calculateSplits(double totalAmount) {
    List<Split> splits = [];

    if (_selectedSplit == "Equal") {
      final double share = totalAmount / widget.group.members.length;
      splits = widget.group.members.map((m) => Split(
        userId: m.uid,
        amountOwed: share,
        percentage: 0,
      )).toList();
    } 
    else if (_selectedSplit == "Percentage") {
      for (var m in widget.group.members) {
        double percent = _percentages[m.name] ?? 0.0;
        double owed = totalAmount * (percent / 100);
        splits.add(Split(userId: m.uid, amountOwed: owed, percentage: percent));
      }
    } 
    else if (_selectedSplit == "Shares") {
      int totalShares = _shares.values.fold(0, (sum, item) => sum + item);
      for (var m in widget.group.members) {
        int shareCount = _shares[m.name] ?? 0;
        double owed = totalShares > 0 ? totalAmount * (shareCount / totalShares) : 0;
        splits.add(Split(userId: m.uid, amountOwed: owed, percentage: 0));
      }
    } 
    else if (_selectedSplit == "Exact Amount") {
       for (var m in widget.group.members) {
         double amount = _exactAmounts[m.name] ?? 0.0;
         splits.add(Split(userId: m.uid, amountOwed: amount, percentage: 0)); // Percentage 0 or calc it? 0 is fine.
       }
    }
    return splits;
  }

  Future<void> _saveExpense() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPayerId == null) return;

    final splitError = _validateSplitInput();
    if (splitError != null) {
      _showValidationDialog(splitError);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final double amount = double.parse(_amountController.text.trim());
      
      // 3. Payer ID is already stored directly
      String payerId = _selectedPayerId!;

      // 4. Calculate Splits
      final splits = _calculateSplits(amount);

      final catObj = _categories.firstWhere((c) => c['id'] == _selectedCategoryId);
      final String emoji = catObj['emoji'];

      final List<String> participants = widget.group.members.map((m) => m.uid).toList();

      final newExpense = ExpenseEntity(
        id: widget.existingExpense?.id ?? '', 
        groupId: widget.group.id,
        title: _titleController.text.trim(),
        amount: amount,
        payerId: payerId,
        // ✅ CRITICAL FIX: Save MY ID as Creator immediately if it's a new expense
        creatorId: widget.existingExpense?.creatorId ?? context.read<AuthProvider>().currentUser?.uid, 
        date: _selectedDate,
        splitMethod: _selectedSplit.toLowerCase(),
        splits: splits,
        categoryEmoji: emoji,
        note: _noteController.text.trim(),
        participants: participants,
      );

      final provider = Provider.of<ExpenseProvider>(context, listen: false);
      bool success;
      
      final currentUser = context.read<AuthProvider>().currentUser;

      if (isEditing) {
        success = await provider.updateExpense(newExpense, myUserId: currentUser?.uid, members: widget.group.members, groupName: widget.group.name);
      } else {
        success = await provider.addExpense(newExpense, myUserId: currentUser?.uid, members: widget.group.members, groupName: widget.group.name);
      }

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(isEditing ? "Expense updated!" : "Expense saved!"))
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.errorMessage ?? "Failed to save"), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showValidationDialog("An unexpected error occurred: $e");
    }
  }

  Future<void> _showValidationDialog(String message) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Check your inputs"),
        content: Text(message),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text("OK"))],
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDate: _selectedDate,
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    // If no members, show warning to prevent empty dropdowns
    if (widget.group.members.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text("Add Expense")),
        body: Center(child: Text("Please add members to the group first.")),
      );
    }

    final title = isEditing ? "Edit Expense" : "Add Expense";

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(title, style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.primary)),
                SizedBox(height: 12),

                // TITLE INPUT
                TextFormField(
                  controller: _titleController,
                  enabled: !_isLoading,
                  decoration: InputDecoration(
                    labelText: "Title",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? "Required" : null,
                ),
                SizedBox(height: 12),

                // AMOUNT INPUT
                TextFormField(
                  controller: _amountController,
                  enabled: !_isLoading,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: "Amount (JOD)",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return "Required";
                    if (double.tryParse(v) == null) return "Invalid number";
                    return null;
                  },
                ),
                SizedBox(height: 20),

                // CATEGORY CHIPS
                Text("Category", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.primary)),
                SizedBox(height: 10),
                Wrap(
                  spacing: 14, runSpacing: 14,
                  children: _categories.map((cat) {
                    final bool selected = cat["id"] == _selectedCategoryId;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategoryId = cat["id"]),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 46, height: 46,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected ? AppColors.primary : AppColors.primary.withOpacity(0.08),
                            ),
                            child: Center(
                              child: Text(cat["emoji"], style: TextStyle(fontSize: 24)),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(cat["label"], style: TextStyle(fontSize: 11, color: selected ? AppColors.primary : Colors.black87)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: 22),

                // PAYER & SPLIT DROPDOWNS
                Text("Who paid & split", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.primary)),
                SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        flex: 2, // Give more space to Name
                        child: DropdownButtonFormField<String>(
                          isExpanded: true, // truncates long text
                          value: _selectedPayerId, // ✅ USE UID
                          decoration: InputDecoration(labelText: "Paid by", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                          // ✅ MAP UIDs AS VALUES
                          items: widget.group.members.map((m) => DropdownMenuItem(
                            value: m.uid, 
                            child: Text(m.name, maxLines: 1, overflow: TextOverflow.ellipsis)
                          )).toList(),
                          onChanged: (val) => setState(() => _selectedPayerId = val),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        flex: 1, // "Equal" or "Shares" is short
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          value: _selectedSplit,
                          decoration: InputDecoration(labelText: "Split method", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                          items: [
                            DropdownMenuItem(value: "Equal", child: Text("Equal")),
                            DropdownMenuItem(value: "Percentage", child: Text("Percentage")),
                            DropdownMenuItem(value: "Shares", child: Text("Shares")),
                            DropdownMenuItem(value: "Exact Amount", child: Text("Exact Amount")),
                            if (_selectedSplit == "Settlement") 
                              DropdownMenuItem(value: "Settlement", child: Text("Settlement")),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() { _selectedSplit = val; _initSplitControls(); });
                          },
                        ),
                      ),
                    ],
                  ),

                // DYNAMIC SPLIT CARDS
                if (_selectedSplit == "Percentage") ...[
                  SizedBox(height: 14),
                  _buildPercentageCard(),
                ] else if (_selectedSplit == "Shares") ...[
                  SizedBox(height: 14),
                  _buildSharesCard(),
                ] else if (_selectedSplit == "Exact Amount") ...[
                  SizedBox(height: 14),
                  _buildExactAmountCard(),
                ],

                SizedBox(height: 20),

                // DATE PICKER
                Text("Date", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.primary)),
                SizedBox(height: 8),
                GestureDetector(
                  onTap: _pickDate,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.black26)),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today, size: 18, color: AppColors.primary),
                        SizedBox(width: 10),
                        Text("${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}", style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20),

                // NOTE INPUT
                Text("Note (optional)", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.primary)),
                SizedBox(height: 8),
                TextFormField(
                  controller: _noteController,
                  maxLines: 3,
                  decoration: InputDecoration(hintText: "Add a note...", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                ),

                SizedBox(height: 28),

                // SUBMIT BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveExpense,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: _isLoading 
                      ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(isEditing ? "Save Changes" : "Add Expense", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                ),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- WIDGETS ---
  Widget _buildPercentageCard() {
    double sum = _percentages.values.fold(0, (p, c) => p + c);
    bool valid = (sum - 100.0).abs() <= 0.1;

    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))]),
      child: Column(
        children: [
          Row(children: [Text("Custom percentages", style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary)), Spacer(), Text("Total: ${sum.toStringAsFixed(1)}%", style: TextStyle(color: valid ? Colors.green : Colors.redAccent, fontWeight: FontWeight.w600))]),
          SizedBox(height: 10),
          ...widget.group.members.map((m) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(children: [
                Expanded(child: Text(m.name, style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w500))),
                SizedBox(
                  width: 80,
                  child: TextField(
                    controller: _percentageCtrls[m.name],
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(isDense: true, suffixText: "%", border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                    onChanged: (val) => setState(() => _percentages[m.name] = double.tryParse(val) ?? 0.0),
                  ),
                )
              ]),
            );
          })
        ],
      ),
    );
  }

  Widget _buildSharesCard() {
    int total = _shares.values.fold(0, (p, c) => p + c);

    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))]),
      child: Column(
        children: [
          Row(children: [Text("Shares per member", style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary)), Spacer(), Text("Total: $total", style: TextStyle(color: total > 0 ? Colors.green : Colors.redAccent, fontWeight: FontWeight.w600))]),
          SizedBox(height: 10),
          ...widget.group.members.map((m) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(children: [
                Expanded(child: Text(m.name, style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w500))),
                SizedBox(
                  width: 80,
                  child: TextField(
                    controller: _sharesCtrls[m.name],
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                    onChanged: (val) => setState(() => _shares[m.name] = int.tryParse(val) ?? 0),
                  ),
                )
              ]),
            );
          })
        ],
      ),
    );
  }

  Widget _buildExactAmountCard() {
    double totalEntered = _exactAmounts.values.fold(0, (p, c) => p + c);
    double targetAmount = double.tryParse(_amountController.text) ?? 0.0;
    double remaining = targetAmount - totalEntered;
    bool valid = remaining.abs() < 0.01;

    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))]),
      child: Column(
        children: [
          Row(children: [
             Text("Exact Amounts", style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary)), 
             Spacer(), 
             Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                 Text("Total: ${totalEntered.toStringAsFixed(2)}", style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                 if (!valid) Text(remaining > 0 ? "Remaining: ${remaining.toStringAsFixed(2)}" : "Over: ${(-remaining).toStringAsFixed(2)}", style: TextStyle(color: Colors.redAccent, fontSize: 12)),
             ])
          ]),
          SizedBox(height: 10),
          ...widget.group.members.map((m) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(children: [
                Expanded(child: Text(m.name, style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w500))),
                SizedBox(
                  width: 100,
                  child: TextField(
                    controller: _exactAmountsCtrls[m.name],
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(isDense: true, prefixText: "", border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                    onChanged: (val) => setState(() => _exactAmounts[m.name] = double.tryParse(val) ?? 0.0),
                  ),
                )
              ]),
            );
          })
        ],
      ),
    );
  }
}