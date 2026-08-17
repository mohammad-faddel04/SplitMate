import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../services/payment_service.dart';
import '../entities/credit_card_entity.dart';
import 'payment_strategy.dart';

import '../providers/auth_provider.dart';

class CardPaymentStrategy implements PaymentStrategy {
  @override
  String get id => 'Card';

  @override
  String get name => 'Card';

  @override
  IconData get icon => Icons.credit_card;

  @override
  Future<(bool, String?)> checkAvailability(BuildContext context, String fromUid, String toUid) async {
    final userProv = Provider.of<UserProvider>(context, listen: false);
    final authProv = Provider.of<AuthProvider>(context, listen: false);
    final currentUser = authProv.currentUser;
    
    // ADMIN/MANUAL OVERRIDE: 
    // If the current logged-in user is NOT the Payer (e.g. Admin recording payment for someone else),
    // we bypass strict card checks. We assume Admin is manually recording a payment made externally.
    if (currentUser != null && currentUser.uid != fromUid) {
      return (true, null); // Always available as "Manual Record"
    }

    // NORMAL FLOW: Payer is the User
    // 1. Get Payer's Valid Cards
    final validCards = PaymentService.getValidCards(userProv.cards);
    if (validCards.isEmpty) {
      return (false, "You have no saved cards");
    }

    // 2. CHECK: Does Receiver have cards? (Async)
    bool receiverHasCards = false;
    try {
      receiverHasCards = await userProv.checkPeerHasCards(toUid);
    } catch (_) {
      receiverHasCards = false;
    }

    if (!receiverHasCards) {
      return (false, "Receiver has no saved cards to receive funds");
    }

    return (true, null);
  }

  @override
  Future<Map<String, dynamic>?> pay(BuildContext context, PaymentContext data) async {
    final userProv = Provider.of<UserProvider>(context, listen: false);//for cards
    final authProv = Provider.of<AuthProvider>(context, listen: false);//for current user
    final currentUser = authProv.currentUser;

    // ADMIN/MANUAL FLOW
    if (currentUser != null && currentUser.uid != data.fromUid) {
      // Show confirmation for manual recording
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Record External Payment"),
          content: const Text("You are recording a card payment on behalf of this user. No actual card charge will occur in the app.\n\nProceed?"),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true), 
              child: const Text("Record")
            ),
          ],
        )
      );
      
      if (confirm == true) {
        return {
          "method": "Card (External)",
          "amount": data.amount,
          // No cardId because it's external
        };
      }
      return null;
    }

    // NORMAL FLOW
    final validCards = PaymentService.getValidCards(userProv.cards);
    
    if (validCards.isEmpty) return null;

    CreditCardEntity? selectedCard = validCards.first;

    final result = await showModalBottomSheet<CreditCardEntity>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Select Card", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  ...validCards.map((card) {
                     final isSelected = selectedCard?.id == card.id;
                     return ListTile(
                       leading: Icon(Icons.credit_card, color: isSelected ? const Color(0xFF0A4A6A) : Colors.grey),
                       title: Text(PaymentService.getCardDisplayName(card)),
                       trailing: isSelected ? const Icon(Icons.check_circle, color: Color(0xFF0A4A6A)) : null,
                       onTap: () {
                         setState(() {
                           selectedCard = card;
                         });
                       },
                     );
                  }),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0A4A6A), foregroundColor: Colors.white),
                      onPressed: () => Navigator.pop(ctx, selectedCard),
                      child: const Text("Confirm Card"),
                    ),
                  )
                ],
              ),
            );
          }
        );
      }
    );

    if (result != null) {
      return {
        "method": "Card",
        "amount": data.amount,
        "cardId": result.id
      };
    }
    
    return null; // Cancelled
  }
}
