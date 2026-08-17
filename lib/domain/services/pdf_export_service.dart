
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:universal_html/html.dart' as html;

import '../entities/group_entity.dart';
import '../entities/expense_entity.dart';
import '../services/balance_simplification_service.dart';

class PdfExportService {
  static Future<void> generateAndShareReport({
    required GroupEntity group,
    required List<ExpenseEntity> expenses,
    required List<Settlement> outstandingSettlements,
    required String currentUserId,
    required bool isFullReport,
  }) async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('MM/dd/yy');

    // =========================================================================
    // 1. DATA PREPARATION & RUNNING BALANCE
    // =========================================================================
    
    // Map<UserId, AmountOwedToMe>
    // Positive: They owe me. Negative: I owe them.
    // Running balances are used per-row in the history table below
    
    // We need to process OLDER to NEWER to build the running balance
    // But we want to display NEWER to OLDER.
    // So we build distinct rows, then reverse.
    
    List<List<String>> historyRows = [];


    // STABLE SORT: Preserve original order if dates are equal
    // This ensures that "Bill" (entered first) processes before "Payment" (entered second) on the same day.
    List<ExpenseEntity> sortedExpenses = [];
    final indexedExpenses = expenses.asMap().entries.toList();
    
    indexedExpenses.sort((a, b) {
       final dateComp = a.value.date.compareTo(b.value.date);
       if (dateComp != 0) return dateComp;
       return a.key.compareTo(b.key); // Tie-breaker: Original Index
    });

    sortedExpenses = indexedExpenses.map((e) => e.value).toList();

    // CATEGORY MAPPING (From AddExpenseScreen)
    final categoryMap = {
      "💳": "General",
      "🍔": "Food",
      "🛒": "Groceries",
      "🚕": "Transport",
      "🎉": "Fun",
      "🏠": "Home",
      "💡": "Bills",
    };

    // GLOBAL BALANCE TRACKER (Map<UserId, NetBalance>)
    // Positive = Owed to them (Creditor state relative to 0)
    // Wait, let's stick to the Service's convention:
    // Positive = Creditor (They are owed money)
    // Negative = Debtor (They owe money)
    Map<String, double> globalBalances = {};
    for (var m in group.members) {
      globalBalances[m.uid] = 0.0;
    }

    final balanceService = BalanceSimplificationService();
    String lastBalanceStr = "Settled";

    for (var exp in sortedExpenses) {
      final isSettlement = exp.splitMethod == 'settlement' || exp.splitMethod == 'reimbursement';
      final isPayer = exp.payerId == currentUserId;
      final isInvolved = exp.splits.any((s) => s.userId == currentUserId);

      // --- 1. UPDATE GLOBAL BALANCES ---
      // We apply the transaction to the global state exactly like the provider does
      
      // Payer adds to their balance (They paid, so they are owed more / owe less)
      globalBalances[exp.payerId] = (globalBalances[exp.payerId] ?? 0.0) + exp.amount;

      // Splitters subtract from their balance (They consumed, so they owe more)
      for (var split in exp.splits) {
         // Handle cast safely
         final uid = split.userId;
         final amount = split.amountOwed;
         globalBalances[uid] = (globalBalances[uid] ?? 0.0) - amount;
      }
      
      // --- 2. CALCULATE SIMPLIFIED SETTLEMENTS ---
      // This tells us the "True" state of debts after this transaction
      final simplifications = balanceService.simplifyBalances(Map<String, double>.from(globalBalances));

      // --- 3. FILTER FOR CURRENT USER ---
      // We want to know: "Who do I owe?" or "Who owes me?"
      // Ideally, the simplification list contains:
      // Settlement(from: Me, to: X, amount: 50) -> I owe X 50
      // Settlement(from: Y, to: Me, amount: 30) -> Y owes Me 30
      
      
      // Calculate debts for general usage or fallback
      final myDebts = simplifications.where((s) => s.fromUid == currentUserId).toList();
      final myCredits = simplifications.where((s) => s.toUid == currentUserId).toList();
      
      String generalBalanceStr = "Settled";
      if (myDebts.isNotEmpty) {
        final s = myDebts.first; 
        final toName = _getName(s.toUid, group);
        generalBalanceStr = "You owe $toName ${s.amount.toStringAsFixed(2)} ${group.currency}";
      } else if (myCredits.isNotEmpty) {
        final s = myCredits.first;
        final fromName = _getName(s.fromUid, group);
        generalBalanceStr = "$fromName owes You ${s.amount.toStringAsFixed(2)} ${group.currency}";
      }

      // --- ROW GENERATION ---
      // Show row if:
      // 1. Full Report
      // 2. User is Payer
      // 3. User is Involved (Splitter)
      // 4. User's Balance Changed (Indirect effect)
      
      bool balanceChanged = generalBalanceStr != lastBalanceStr;
      lastBalanceStr = generalBalanceStr;

      bool showRow = isFullReport || isPayer || isInvolved || balanceChanged;
      
      if (showRow) {
          String title = isSettlement ? "Payment" : exp.title;
          String date = dateFormat.format(exp.date);
          String payerName = isPayer ? "You" : _getName(exp.payerId, group);
          String paidTo = isSettlement 
              ? (exp.splits.first.userId == currentUserId ? "You" : _getName(exp.splits.first.userId, group))
              : "Group";
          String amount = exp.amount.toStringAsFixed(2);

          // METHOD LOGIC
          String method = "Split";
          if (isSettlement) {
             method = "Cash"; 
             if (exp.note?.toLowerCase().contains("card") == true) method = "Card";
          } else {
             method = "Bill";
          }

          String balanceStr = "";
          String otherUserId = "";
          if (isSettlement) {
             otherUserId = isPayer ? exp.splits.first.userId : exp.payerId;
          } else {
             if (!isPayer && isInvolved) {
                otherUserId = exp.payerId;
             }
          }

          if (otherUserId.isNotEmpty && otherUserId != currentUserId) {
               final s = simplifications.firstWhere(
                  (s) => (s.fromUid == currentUserId && s.toUid == otherUserId) || 
                         (s.toUid == currentUserId && s.fromUid == otherUserId),
                  orElse: () => Settlement(fromUid: '', toUid: '', amount: 0),
               );

               if (s.amount > 0.01) {
                  if (s.fromUid == currentUserId) {
                       final toName = _getName(s.toUid, group);
                       balanceStr = "You owe $toName ${s.amount.toStringAsFixed(2)} ${group.currency}";
                  } else {
                       final fromName = _getName(s.fromUid, group);
                       balanceStr = "$fromName owes You ${s.amount.toStringAsFixed(2)} ${group.currency}";
                  }
               } else {
                  balanceStr = "Settled";
               }
          } else {
             balanceStr = generalBalanceStr;
          }
          
          historyRows.add([title, date, payerName, paidTo, method, amount, balanceStr]);
      }
    }

    historyRows = historyRows.reversed.toList(); // Newest first

    // =========================================================================
    // CATEGORY SUMMARY (Adjusted for Report Type)
    // =========================================================================
    // ... (rest of category logic same as before, skipping re-calc) ...
    // Note: We need to RE-RUN the loop or extract logic. 
    // Optimization: Do it in one loop above? 
    // Yes, but let's just re-iterate 'reportExpenses' for safety and clarity as they are filtered.
    
    double totalAppliesSpending = 0.0; 
    double myTotalShare = 0.0;
    Map<String, Map<String, double>> categoryStats = {};

    final reportExpenses = sortedExpenses.where((exp) {
      if (isFullReport) return true;
      return exp.payerId == currentUserId || exp.splits.any((s) => s.userId == currentUserId);
    }).toList();

    for (var exp in reportExpenses) {
        final isSettlement = exp.splitMethod == 'settlement' || exp.splitMethod == 'reimbursement';
        final isInvolved = exp.splits.any((s) => s.userId == currentUserId);

        if (!isSettlement) {
          String emoji = exp.categoryEmoji ?? "💳";
          String cat = categoryMap[emoji] ?? "General";
          
          totalAppliesSpending += exp.amount;
          
          double myShareAmount = 0.0;
          if (isInvolved) {
               final mySplit = exp.splits.cast<Split>().firstWhere((s) => s.userId == currentUserId, orElse: () => const Split(userId: '', amountOwed: 0));
               myShareAmount = mySplit.amountOwed;
               myTotalShare += myShareAmount;
          }

          if (!categoryStats.containsKey(cat)) categoryStats[cat] = {"total": 0.0, "myShare": 0.0};
          categoryStats[cat]!["total"] = (categoryStats[cat]!["total"]!) + exp.amount;
          categoryStats[cat]!["myShare"] = (categoryStats[cat]!["myShare"]!) + myShareAmount;
        }
    }

    // =========================================================================
    // PAGE BUILD
    // =========================================================================
    final groupName = group.name;
    final currentDateStr = DateFormat('MMM d, yyyy').format(DateTime.now());
    final reportTitle = isFullReport ? "Group Activity Report (Full)" : "Personal Activity Report";

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.copyWith(
          marginLeft: 40, marginRight: 40, marginTop: 40, marginBottom: 40
        ),
        build: (pw.Context context) {
          return [
            // Header
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                   pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                     pw.Text(reportTitle, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                     pw.Text("Group: $groupName", style: const pw.TextStyle(fontSize: 12)),
                   ]),
                   pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
                     pw.Text(currentDateStr, style: const pw.TextStyle(color: PdfColors.grey)),
                     pw.Text("Generated By: ${_getName(currentUserId, group)} (You)"),
                   ])
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // --- SECTION 1: SPENDING SUMMARY ---
             pw.Text("Spending Breakdown", style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
             pw.SizedBox(height: 8),
             pw.Container(
               decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300)),
               child: pw.Column(
                 children: [
                   pw.Container(
                      color: PdfColors.grey200,
                      padding: const pw.EdgeInsets.all(5),
                      child: pw.Row(
                        children: [
                          pw.Expanded(flex: 2, child: pw.Text("Category", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                          pw.Expanded(flex: 1, child: pw.Text("Total", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                          if (!isFullReport) pw.Expanded(flex: 1, child: pw.Text("Your Share", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                        ]
                      )
                   ),
                   pw.Container(
                     padding: const pw.EdgeInsets.all(5),
                      decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300))),
                      child: pw.Row(
                        children: [
                          pw.Expanded(flex: 2, child: pw.Text("Overall", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                          pw.Expanded(flex: 1, child: pw.Text("${totalAppliesSpending.toStringAsFixed(2)} ${group.currency}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                          if (!isFullReport) pw.Expanded(flex: 1, child: pw.Text("${myTotalShare.toStringAsFixed(2)} ${group.currency}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                        ]
                      )
                   ),
                   ...categoryStats.entries.map((entry) {
                      return pw.Container(
                         padding: const pw.EdgeInsets.all(5),
                         child: pw.Row(
                           children: [
                             pw.Expanded(flex: 2, child: pw.Text(entry.key)),
                             pw.Expanded(flex: 1, child: pw.Text(entry.value["total"]!.toStringAsFixed(2))),
                             if (!isFullReport) pw.Expanded(flex: 1, child: pw.Text(entry.value["myShare"]!.toStringAsFixed(2))),
                           ]
                         )
                      );
                   }),
                 ]
               )
             ),
            pw.SizedBox(height: 20),

            // --- SECTION 2: OUTSTANDING DEBTS ---
             (() {
                 final relevantDebts = isFullReport 
                    ? outstandingSettlements 
                    : outstandingSettlements.where((s) => s.fromUid == currentUserId || s.toUid == currentUserId).toList();

                 if (relevantDebts.isEmpty) return pw.SizedBox();
                 
                  return pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                       pw.Text("Current Outstanding Debts", style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                       pw.SizedBox(height: 8),
                       pw.TableHelper.fromTextArray(
                          context: context,
                          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                          headerDecoration: const pw.BoxDecoration(color: PdfColors.redAccent),
                          cellAlignment: pw.Alignment.centerLeft,
                          headerAlignment: pw.Alignment.centerLeft,
                          data: [
                            ["From", "To", "Amount"],
                            ...relevantDebts.map((s) => [
                              s.fromUid == currentUserId ? "You" : _getName(s.fromUid, group),
                              s.toUid == currentUserId ? "You" : _getName(s.toUid, group),
                              "${s.amount.toStringAsFixed(2)} ${group.currency}",
                            ]),
                          ]
                       ),
                       pw.SizedBox(height: 20),
                    ]
                  );
             })(),

            // --- SECTION 3: HISTORY ---
            pw.Text("Activity History", style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              context: context,
              border: null,
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.blue800),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.blue50),
              rowDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300))),
              cellAlignment: pw.Alignment.centerLeft,
              headerAlignment: pw.Alignment.centerLeft,
              columnWidths: {
                0: const pw.FlexColumnWidth(2), 
                1: const pw.FlexColumnWidth(1.2), 
                2: const pw.FlexColumnWidth(1.2), 
                3: const pw.FlexColumnWidth(1.2), 
                4: const pw.FlexColumnWidth(1.0), // Method 
                5: const pw.FlexColumnWidth(1.2), // Amount
                6: const pw.FlexColumnWidth(1.8), // Balance
              },
              data: [
                ["Title", "Date", "Payer", "Paid To", "Type", "Amount", "Balance"],
                ...historyRows
              ],
            ),
          ];
        },
      ),
    );

    final bytes = await pdf.save();

    String fileName = 'SplitMate_Report_${group.id}_${isFullReport ? "Full" : "Personal"}.pdf';

    if (kIsWeb) {
      final blob = html.Blob([bytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement()
        ..href = url
        ..style.display = 'none'
        ..download = fileName;
      html.document.body?.children.add(anchor);
      anchor.click();
      html.document.body?.children.remove(anchor);
      html.Url.revokeObjectUrl(url);
    } else {
      final output = await getTemporaryDirectory();
      final file = File("${output.path}/$fileName");
      await file.writeAsBytes(bytes);
      await Share.shareXFiles([XFile(file.path)], text: 'SplitMate Report for $groupName');
    }
  }

  static String _getName(String uid, GroupEntity group) {
    try {
      return group.members.firstWhere((m) => m.uid == uid).name;
    } catch (_) {
      return "Unknown";
    }
  }
}
