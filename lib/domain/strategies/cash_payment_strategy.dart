import 'package:flutter/material.dart';
import 'payment_strategy.dart';

class CashPaymentStrategy implements PaymentStrategy {
  @override
  String get id => 'Cash';

  @override
  String get name => 'Cash';

  @override
  IconData get icon => Icons.money;

  @override
  Future<(bool, String?)> checkAvailability(BuildContext context, String fromUid, String toUid) async {
    // Cash is always available
    return (true, null);
  }

  @override
  Future<Map<String, dynamic>?> pay(BuildContext context, PaymentContext data) async {
    return {
      "method": "Cash",
      "amount": data.amount,
    };
  }
}
