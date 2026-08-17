import '../entities/expense_entity.dart';
import '../entities/group_entity.dart';

class BalanceSimplificationService {
  
  /// 1. CALCULATE BALANCES
  /// Returns a map where key is UID and value is balance
  /// Positive = Creditor (Owed money)
  /// Negative = Debtor (Owes money)
  Map<String, double> calculateBalances(
    List<ExpenseEntity> expenses,
    List<GroupMember> members,
  ) {
    final balances = <String, double>{};

    // Initialize 0.0 for every UID
    for (var m in members) {
      balances[m.uid] = 0.0;
    }

    for (var exp in expenses) {
      // Payer (Creditor) -> Gets Positive Balance
      balances[exp.payerId] = (balances[exp.payerId] ?? 0) + exp.amount;

      // Splitters (Debtors) -> Get Negative Balance
      for (var split in exp.splits) {
        balances[split.userId] = (balances[split.userId] ?? 0) - split.amountOwed;
      }
    }

    return balances;
  }

  /// 2. SIMPLIFY BALANCES (Global Optimization)
  /// Returns list of settlements: A should pay B this amount.
  List<Settlement> simplifyBalances(Map<String, double> balances) {
    final settlements = <Settlement>[];

    // Separate debtors and creditors
    final debtors = balances.entries
        .where((e) => e.value < -0.01) // Filter out zero/dust balances
        .toList();
    final creditors = balances.entries
        .where((e) => e.value > 0.01)
        .toList();

    int i = 0;
    int j = 0;

    while (i < debtors.length && j < creditors.length) {
      final debtor = debtors[i];
      final creditor = creditors[j];

      // Calculate settlement amount (The smaller of the absolute values)
      double rawAmount = debtor.value.abs() < creditor.value 
          ? debtor.value.abs() 
          : creditor.value;
          
      // Round to 2 decimals to prevent floating point errors
      final amount = (rawAmount * 100).round() / 100;

      // Add settlement
      settlements.add(
        Settlement(
          fromUid: debtor.key,
          toUid: creditor.key,
          amount: amount,
        ),
      );

      // Update balances for next iteration
      debtors[i] = MapEntry(debtor.key, debtor.value + amount);
      creditors[j] = MapEntry(creditor.key, creditor.value - amount);

      // Move to next debtor/creditor if settled (close to 0)
      if (debtors[i].value.abs() < 0.01) i++;
      if (creditors[j].value < 0.01) j++;
    }

    return settlements;
  }

  /// 3. GET MY REPAYMENTS (The New Feature) [Logic Merged Here]
  /// Uses the simplification logic to tell 'myUid' exactly who to pay.
  List<SettleUpSuggestion> getSuggestedRepayments({
    required Map<String, double> balances,
    required String myUid,
    required List<GroupMember> members,
  }) {
    // 1. Get the global optimized list of "Who pays Whom"
    final allSettlements = simplifyBalances(balances);

    // 2. Filter only the ones where I am the Payer ("fromUid")
    final myDebts = allSettlements.where((s) => s.fromUid == myUid).toList();

    // 3. Convert to simple suggestions for the UI
    return myDebts.map((s) {
      return SettleUpSuggestion(
        toUserId: s.toUid,
        toUserName: getNameFromUid(s.toUid, members),
        amount: s.amount,
      );
    }).toList();
  }

  /// Helper to get name from UID
  String getNameFromUid(String uid, List<GroupMember> members) {
    try {
      return members.firstWhere((m) => m.uid == uid).name;
    } catch (e) {
      return "Unknown";
    }
  }
}

// --- DATA CLASSES ---

/// Represents a raw settlement transaction
class Settlement {
  final String fromUid;
  final String toUid;
  final double amount;

  Settlement({
    required this.fromUid,
    required this.toUid,
    required this.amount,
  });
}

/// Represents a UI suggestion for the current user
class SettleUpSuggestion {
  final String toUserId;
  final String toUserName;
  final double amount;

  SettleUpSuggestion({
    required this.toUserId,
    required this.toUserName,
    required this.amount,
  });
}