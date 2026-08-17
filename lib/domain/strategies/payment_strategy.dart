import 'package:flutter/material.dart';

/// Context data required to process a payment
class PaymentContext {
  final String groupId;
  final String fromUid;
  final String toUid;
  final double amount;
  
  PaymentContext({
    required this.groupId,
    required this.fromUid,
    required this.toUid,
    required this.amount,
  });
}

/// Abstract Strategy for Payment Methods
abstract class PaymentStrategy {
  String get id;
  String get name;
  IconData get icon;
  
  /// Check if this payment method is available for the given context
  /// Returns a tuple of (isAvailable, unavailableReason)
  Future<(bool, String?)> checkAvailability(BuildContext context, String fromUid, String toUid);
  
  /// Execute the payment process
  /// Returns map of result data if successful (e.g. {amount: 50, method: 'Cash'}) or null if cancelled/failed
  Future<Map<String, dynamic>?> pay(BuildContext context, PaymentContext data);
}
