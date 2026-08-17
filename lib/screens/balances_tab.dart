// ignore_for_file: prefer_const_constructors, use_build_context_synchronously, deprecated_member_use

import 'package:flutter/material.dart' hide Split;
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../domain/entities/group_entity.dart';
import '../../../domain/entities/expense_entity.dart';
import '../../../domain/providers/expense_provider.dart';
import '../../../domain/providers/auth_provider.dart'; 
import '../../../domain/services/balance_simplification_service.dart';
import '../../../domain/services/pdf_export_service.dart';
import '../../../domain/strategies/payment_strategy.dart';
import '../../../domain/strategies/cash_payment_strategy.dart';
import '../../../domain/strategies/card_payment_strategy.dart';


class BalancesTab extends StatefulWidget {
  final GroupEntity group;

  const BalancesTab({super.key, required this.group});

  @override
  State<BalancesTab> createState() => _BalancesTabState();
}

class _BalancesTabState extends State<BalancesTab> {
  // Service now accessed via Provider


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ExpenseProvider>(context, listen: false)
          .listenToExpenses(widget.group.id);
    });
  }

  String _getName(String uid) {
    if (uid == Provider.of<AuthProvider>(context, listen: false).currentUser?.uid) {
      return "You";
    }
    try {
      return widget.group.members.firstWhere((m) => m.uid == uid).name;
    } catch (e) {
      return "Unknown";
    }
  }

  // Logic moved to ExpenseProvider


  
  /*
    REFACTORED: Uses Strategy Pattern for Payments.
    This allows easy addition of new payment methods (e.g. Crypto, Bank Transfer) 
    without modifying this UI file heavily.
  */
  final List<PaymentStrategy> _paymentStrategies = [
    CashPaymentStrategy(),
    CardPaymentStrategy(),
  ];

  void _showPaymentDialog(String fromUid, String toUid, double maxAmount) async {
    final fromName = _getName(fromUid);
    final toName = _getName(toUid);
    
    // Default values
    final amountController = TextEditingController(text: maxAmount.toStringAsFixed(2));
    PaymentStrategy selectedStrategy = _paymentStrategies.first; // Default to Cash

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogStateContext, setDialogState) {
          return AlertDialog(
            title: const Text("Make Payment"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("$fromName pays $toName", style: const TextStyle(color: Colors.black54)),
                  const SizedBox(height: 16),
                  
                  // Amount Input
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: "Amount (JOD)", border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 20),
                  
                  const Text("Payment Method", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),

                  // Dynamic Strategy List
                  ..._paymentStrategies.map((strategy) {
                    final isSelected = selectedStrategy.id == strategy.id;
                    
                    return FutureBuilder<(bool, String?)>(
                      future: strategy.checkAvailability(context, fromUid, toUid),
                      builder: (context, snapshot) {
                        final isAvailable = snapshot.data?.$1 ?? false; 
                        final reason = snapshot.data?.$2;

                        // If not available and we haven't loaded yet, show loading or disable?
                        // If snapshot not has data yet, maybe just show disabled or loading?
                        // For simplicity, we assume fast checks or just disable if null.
                        final enabled = snapshot.hasData && isAvailable;

                        return Opacity(
                          opacity: enabled ? 1.0 : 0.5,
                          child: ListTile(
                            leading: Icon(strategy.icon, color: isSelected ? const Color(0xFF0A4A6A) : Colors.grey),
                            title: Text(strategy.name),
                            subtitle: enabled ? null : Text(reason ?? "Unavailable", style: const TextStyle(fontSize: 11, color: Colors.red)),
                            trailing: isSelected ? const Icon(Icons.check_circle, color: Color(0xFF0A4A6A)) : null,
                            tileColor: isSelected ? const Color(0xFF0A4A6A).withOpacity(0.1) : null,
                            onTap: enabled ? () {
                              setDialogState(() {
                                selectedStrategy = strategy;
                              });
                            } : null,
                          ),
                        );
                      }
                    );
                  }),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () async {
                  final amt = double.tryParse(amountController.text);
                  if (amt == null || amt <= 0) return;

                  final contextData = PaymentContext(
                    groupId: widget.group.id, 
                    fromUid: fromUid, 
                    toUid: toUid, 
                    amount: amt
                  );

                  // Execute Strategy
                  // Strategy might show its own UI (like card picker)
                  // We close the main dialog first? Or keep it open?
                  // Original design had card picker inside. 
                  // Strategy.pay() returns the details needed to settle.
                  
                  // Close the selection dialog first to allow Strategy to show its own UI if needed cleanly
                  Navigator.pop(ctx); 
                  
                  try {
                    // Use 'context' (parent context) instead of dialogStateContext
                    final result = await selectedStrategy.pay(context, contextData);
                    
                    if (result != null) {
                      // Strategy Successful, perform the actual settlement in Provider
                      if (!mounted) return;
                      await Provider.of<ExpenseProvider>(context, listen: false).createSettlement(
                        groupId: widget.group.id,
                        fromUid: fromUid,
                        toUid: toUid,
                        amount: result['amount'] ?? amt,
                        paymentMethod: result['method'],
                        groupName: widget.group.name,
                        cardId: result['cardId'],
                      );
                      
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Payment recorded!")));
                      }
                    } 
                    // If result is null, the user cancelled inside the strategy UI
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
                    }
                  }
                },
                child: const Text("Pay"),
              )
            ],
          );
        }
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, expenseProv, child) {
        if (expenseProv.isLoading) {
          return Center(child: CircularProgressIndicator(color: Color(0xFF0A4A6A)));
        }

        // Use centralized logic from Provider
        final outstandingSettlements = expenseProv.calculateDebts(widget.group.members);

        final settledHistory = expenseProv.expenses
            .where((e) => e.splitMethod == 'settlement' || e.splitMethod == 'reimbursement')
            .toList();

        settledHistory.sort((a, b) => b.date.compareTo(a.date));

        if (outstandingSettlements.isEmpty && settledHistory.isEmpty) {
          return Center(child: Text("No financial activity yet", style: TextStyle(color: Colors.grey)));
        }

          return ListView(
            padding: EdgeInsets.all(20),
            children: [
              // HEADER with Export Button (Always Visible)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Text("Financial Summary", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                   IconButton(
                      icon: const Icon(Icons.picture_as_pdf, color: Color(0xFF0A4A6A)),
                      tooltip: "Export My Report",
                      onPressed: () async {
                        final authProv = Provider.of<AuthProvider>(context, listen: false);
                        final expenseProv = Provider.of<ExpenseProvider>(context, listen: false);
                        
                        if (authProv.currentUser == null) return;

                        // 1. Show Choice Dialog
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

                        // 2. Generate
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Generating ${isFullReport ? 'Full' : 'Personal'} Report..."), duration: Duration(seconds: 1)),
                        );

                        try {
                          final currentDebts = expenseProv.calculateDebts(widget.group.members);

                          await PdfExportService.generateAndShareReport(
                            group: widget.group,
                            expenses: expenseProv.expenses,
                            outstandingSettlements: currentDebts, 
                            currentUserId: authProv.currentUser!.uid,
                            isFullReport: isFullReport, // Passed Choice
                          );
                        } catch (e) {
                           ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Export failed: $e"), backgroundColor: Colors.red),
                          );
                        }
                      },
                    ),
                ],
              ),
              const SizedBox(height: 20),

              if (outstandingSettlements.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text("Outstanding Debts", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey[700])),
                ),
                ...outstandingSettlements.map((s) => _buildDebtTile(s)),
                SizedBox(height: 25),
              ],

              if (settledHistory.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text("Payment History", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey[700])),
                ),
                ...settledHistory.map((e) => _buildHistoryTile(e)),
              ],
            ],
          );
      },
    );
  }

  Widget _buildDebtTile(Settlement s) {
    final fromName = _getName(s.fromUid);
    final toName = _getName(s.toUid);

    return GestureDetector(
      onTap: () {
        // SECURITY CHECK: Only allow involved users or admins to pay
        final currentUser = context.read<AuthProvider>().currentUser;
        final myId = currentUser?.uid;

        bool isAdmin = false;
        try {
          final me = widget.group.members.firstWhere((m) => m.uid == myId);
          isAdmin = me.role == 'admin' || me.role == 'owner';
        } catch (_) {}

        final isPayer = (myId == s.fromUid);
        final isReceiver = (myId == s.toUid);

        if (isPayer || isReceiver || isAdmin) {
          _showPaymentDialog(s.fromUid, s.toUid, s.amount);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("You cannot settle a debt you are not involved in."),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 2),
            ),
          );
        }
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
          border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            CircleAvatar(radius: 18, backgroundColor: Colors.red.withOpacity(0.1), child: Icon(Icons.arrow_forward, color: Colors.red, size: 18)),
            SizedBox(width: 12),
            Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF0A4A6A)),
                      children: [
                        TextSpan(
                          text: fromName, 
                          style: TextStyle(
                             color: fromName == "You" ? Color(0xFF0A4A6A) : Colors.black87,
                             fontWeight: fromName == "You" ? FontWeight.bold : FontWeight.w600,
                          )
                        ),
                        TextSpan(text: " owes ", style: TextStyle(color: Colors.black54, fontWeight: FontWeight.normal)),
                        TextSpan(
                          text: toName,
                          style: TextStyle(
                             color: toName == "You" ? Color(0xFF0A4A6A) : Colors.black87,
                             fontWeight: toName == "You" ? FontWeight.bold : FontWeight.w600,
                          )
                        ),
                      ],
                    ),
                  ),
                  Text("Tap to pay", style: TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
            ),
            Text("${s.amount} JOD", style: TextStyle(fontSize: 16, color: Colors.redAccent, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryTile(ExpenseEntity e) {
    final payerName = _getName(e.payerId);
    final receiverName = _getName(e.splits.first.userId);
    final dateStr = DateFormat('MMM d').format(e.date);

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green, size: 22),
          SizedBox(width: 12),
          Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   RichText(
                    text: TextSpan(
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                      children: [
                        TextSpan(
                          text: payerName, 
                          style: TextStyle(
                             color: payerName == "You" ? Color(0xFF0A4A6A) : Colors.black87,
                             fontWeight: payerName == "You" ? FontWeight.bold : FontWeight.w600,
                          )
                        ),
                        TextSpan(text: " paid ", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.normal)),
                        TextSpan(
                          text: receiverName,
                          style: TextStyle(
                             color: receiverName == "You" ? Color(0xFF0A4A6A) : Colors.black87,
                             fontWeight: receiverName == "You" ? FontWeight.bold : FontWeight.w600,
                          )
                        ),
                      ],
                    ),
                  ),
                  Text(e.title, style: TextStyle(fontSize: 11, color: Colors.green[700])),
                ],
              ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text("${e.amount} JOD", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green[800])),
              Text(dateStr, style: TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }
}