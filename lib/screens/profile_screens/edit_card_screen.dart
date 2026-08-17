// ignore_for_file: prefer_const_constructors, deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // ✅ NEW: For Backend state

import '../../widgets/background.dart';
import '../../widgets/header_brand_large.dart';
import '../../widgets/back_button_round.dart';
import '../../domain/providers/user_provider.dart'; // ✅ NEW: Your Provider
import '../../domain/entities/credit_card_entity.dart'; // ✅ NEW: Your Entity

class EditCardScreen extends StatefulWidget {
  // ✅ LOGIC: Changed from Map/Index to strong Entity type
  final CreditCardEntity card;

  const EditCardScreen({
    super.key,
    required this.card,
  });

  @override
  State<EditCardScreen> createState() => _EditCardScreenState();
}

class _EditCardScreenState extends State<EditCardScreen> {
  late TextEditingController cardNumber;
  late TextEditingController fullName;
  late TextEditingController expiry;
  late TextEditingController cvv;

  bool expiryValid = true;
  bool cvvValid = true;
  
  // ✅ LOGIC: Loading state for backend
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    // ✅ LOGIC: Load data from the Entity
    cardNumber = TextEditingController(text: _formatInitialNumber(widget.card.number));
    fullName = TextEditingController(text: widget.card.holderName);
    expiry = TextEditingController(text: widget.card.expiryDate);
    cvv = TextEditingController(text: widget.card.cvv);
  }

  // Helper to keep Friend's UI formatting consistent on load
  String _formatInitialNumber(String input) {
    String digits = input.replaceAll(' ', '');
    String formatted = '';
    for (int i = 0; i < digits.length; i++) {
      formatted += digits[i];
      if ((i + 1) % 4 == 0 && i + 1 != digits.length) formatted += ' ';
    }
    return formatted;
  }

  bool isExpiryValid(String value) {
    if (value.length != 5 || !value.contains("/")) return false;

    final parts = value.split("/");
    final mm = int.tryParse(parts[0]);
    final yy = int.tryParse(parts[1]);

    if (mm == null || yy == null) return false;
    if (mm < 1 || mm > 12) return false;

    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Background(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              // ⭐ FIXED HEADER (Back button + centered logo)
              SizedBox(
                height: 70,
                child: Stack(
                  alignment: Alignment.center,
                  children: const [
                    // Back button (left)
                    Positioned(left: 12, child: BackButtonRound()),

                    // Center logo — NOTE: NO showName PARAMETER
                    Center(
                      child: SizedBox(width: 60, child: HeaderBrandLarge()),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 12),

              // TITLE
              const Text(
                "Edit Card",
                style: TextStyle(
                  color: Color(0xFF0A4A6A),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.none,
                ),
              ),

              SizedBox(height: 18),

              // BODY
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 25,
                    vertical: 10,
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 20,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: [
                            // CARD NUMBER
                            TextField(
                              controller: cardNumber,
                              keyboardType: TextInputType.number,
                              maxLength: 19,
                              enabled: !_isLoading, // ✅ LOGIC: Disable while saving
                              onChanged: (value) {
                                String digits = value.replaceAll(' ', '');
                                String formatted = '';

                                for (int i = 0; i < digits.length; i++) {
                                  formatted += digits[i];
                                  if ((i + 1) % 4 == 0 &&
                                      i + 1 != digits.length) {
                                    formatted += ' ';
                                  }
                                }

                                cardNumber.value = TextEditingValue(
                                  text: formatted,
                                  selection: TextSelection.collapsed(
                                    offset: formatted.length,
                                  ),
                                );
                              },
                              decoration: InputDecoration(
                                counterText: "",
                                labelText: "Card Number",
                                prefixIcon: Icon(Icons.credit_card),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),

                            SizedBox(height: 18),

                            // FULL NAME
                            TextField(
                              controller: fullName,
                              enabled: !_isLoading, // ✅ LOGIC
                              onChanged: (v) {
                                fullName.value = fullName.value.copyWith(
                                  text: v.toUpperCase(),
                                  selection: TextSelection.collapsed(
                                    offset: v.length,
                                  ),
                                );
                              },
                              decoration: InputDecoration(
                                labelText: "Full Name",
                                prefixIcon: Icon(Icons.person),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),

                            SizedBox(height: 18),

                            // EXPIRY DATE
                            TextField(
                              controller: expiry,
                              keyboardType: TextInputType.number,
                              maxLength: 5,
                              enabled: !_isLoading, // ✅ LOGIC
                              onChanged: (v) {
                                setState(() {
                                  expiryValid = isExpiryValid(v);
                                });
                              },
                              decoration: InputDecoration(
                                counterText: "",
                                labelText: "Expiry (MM/YY)",
                                prefixIcon: Icon(Icons.date_range),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: expiryValid
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(height: 18),

                            // CVV
                            TextField(
                              controller: cvv,
                              keyboardType: TextInputType.number,
                              maxLength: 4,
                              enabled: !_isLoading, // ✅ LOGIC
                              onChanged: (v) {
                                setState(() {
                                  cvvValid = (v.length == 3 || v.length == 4);
                                });
                              },
                              decoration: InputDecoration(
                                counterText: "",
                                labelText: "CVV",
                                prefixIcon: Icon(Icons.lock_outline),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: cvvValid ? Colors.green : Colors.red,
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(height: 30),

                            // SAVE BUTTON
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFF0A4A6A),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 50,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              // ✅ LOGIC: Connect to Backend
                              onPressed: _isLoading ? null : () async {
                                if (!expiryValid || !cvvValid) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        "Please fix the fields marked in red",
                                      ),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                  return;
                                }

                                setState(() => _isLoading = true); // Start Spinner

                                // 1. Create updated entity (Keep original ID)
                                final updatedCard = CreditCardEntity(
                                  id: widget.card.id,
                                  holderName: fullName.text,
                                  number: cardNumber.text.replaceAll(' ', ''),
                                  expiryDate: expiry.text,
                                  cvv: cvv.text,
                                );

                                // 2. Call Provider
                                final provider = Provider.of<UserProvider>(
                                  context,
                                  listen: false,
                                );
                                final success = await provider.updateCard(updatedCard);

                                setState(() => _isLoading = false); // Stop Spinner

                                if (success) {
                                  debugPrint("SplitMate Log: CREDIT CARD UPDATED SUCCESSFULLY"); // ✅ EVIDENCE
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text("Card updated successfully"),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                  Navigator.pop(context);
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        provider.errorMessage ?? "Failed to update card",
                                      ),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              },
                              // ✅ LOGIC: Show spinner
                              child: _isLoading 
                                ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : Text(
                                    "Save",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                    ),
                                  ),
                            ),

                            SizedBox(height: 30),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}