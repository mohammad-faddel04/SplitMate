// ignore_for_file: prefer_const_constructors, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/background.dart';
import '../../widgets/header_brand_large.dart';
import '../../widgets/back_button_round.dart';
import '../../domain/providers/user_provider.dart'; // ✅ Backend
import '../../domain/entities/credit_card_entity.dart'; // ✅ Backend
import 'profile_screens/saved_cards_screen.dart'; // Adjust path if needed

class AddPaymentMethodScreen extends StatefulWidget {
  const AddPaymentMethodScreen({super.key});

  @override
  State<AddPaymentMethodScreen> createState() => _AddPaymentMethodScreenState();
}

class _AddPaymentMethodScreenState extends State<AddPaymentMethodScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _number = TextEditingController();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _expiry = TextEditingController();
  final TextEditingController _cvv = TextEditingController();

  bool numberValid = false;
  bool nameValid = false;
  bool expiryValid = false;
  bool cvvValid = false;

  bool showSuccess = false;
  bool _localLoading = false;

  /// ------------------- FORMATTERS -------------------
  String formatCardNumber(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      buffer.write(digits[i]);
      if ((i + 1) % 4 == 0 && i + 1 != digits.length) buffer.write(" ");
    }
    return buffer.toString();
  }

  String formatExpiry(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 3) return digits;
    return "${digits.substring(0, 2)}/${digits.substring(2)}";
  }

  bool isExpiryValid(String value) {
    if (value.length != 5 || !value.contains("/")) return false;
    final parts = value.split("/");
    final mm = int.tryParse(parts[0]);
    final yy = int.tryParse(parts[1]);
    if (mm == null || yy == null) return false;
    if (mm < 1 || mm > 12) return false;

    final now = DateTime.now();
    final currentYear = now.year % 100;
    final currentMonth = now.month;

    if (yy < currentYear) return false;
    if (yy == currentYear && mm < currentMonth) return false;

    return true;
  }

  /// ------------------- VALIDATION FEEDBACK -------------------
  Color borderColor(bool valid) => valid ? Colors.green : Colors.red;

  /// ------------------- SAVE CARD (Backend Logic) -------------------
  Future<void> _saveCard() async {
    if (!numberValid || !nameValid || !expiryValid || !cvvValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please fill out all fields correctly.")),
      );
      return;
    }

    setState(() => _localLoading = true);

    // 1. Create Entity
    final newCard = CreditCardEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(), // Temp ID
      number: _number.text.replaceAll(' ', ''),
      holderName: _name.text,
      expiryDate: _expiry.text,
      cvv: _cvv.text,
    );

    // 2. Send to Provider
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final success = await userProvider.addCard(newCard);

    setState(() => _localLoading = false);

    if (success) {
      // 3. UI Success Animation
      setState(() => showSuccess = true);
      await Future.delayed(Duration(seconds: 1));
      
      if (!mounted) return;
      
      // 4. Navigate back to list
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => SavedCardsScreen(cameFromAdd: true)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(userProvider.errorMessage ?? "Failed to add card"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Background(
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  SizedBox(height: 15),
                  BackButtonRound(),
                  HeaderBrandLarge(centered: true),
                  SizedBox(height: 10),
                  Text(
                    "Add Payment Method",
                    style: TextStyle(
                      fontSize: 22,
                      color: Color(0xFF0A4A6A),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 20),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            /// CARD NUMBER
                            TextFormField(
                              controller: _number,
                              keyboardType: TextInputType.number,
                              maxLength: 19,
                              decoration: InputDecoration(
                                labelText: "Card Number",
                                prefixIcon: Icon(Icons.credit_card),
                                filled: true,
                                fillColor: Colors.white,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: borderColor(numberValid)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: borderColor(numberValid), width: 2),
                                ),
                              ),
                              onChanged: (value) {
                                final formatted = formatCardNumber(value);
                                _number.value = TextEditingValue(
                                  text: formatted,
                                  selection: TextSelection.collapsed(offset: formatted.length),
                                );
                                setState(() {
                                  numberValid = formatted.replaceAll(" ", "").length == 16;
                                });
                              },
                            ),
                            SizedBox(height: 20),

                            /// FULL NAME
                            TextFormField(
                              controller: _name,
                              textCapitalization: TextCapitalization.characters,
                              decoration: InputDecoration(
                                labelText: "Full Name",
                                prefixIcon: Icon(Icons.person),
                                filled: true,
                                fillColor: Colors.white,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: borderColor(nameValid)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: borderColor(nameValid), width: 2),
                                ),
                              ),
                              onChanged: (value) {
                                _name.value = TextEditingValue(
                                  text: value.toUpperCase(),
                                  selection: TextSelection.collapsed(offset: value.length),
                                );
                                setState(() {
                                  nameValid = value.trim().length >= 3;
                                });
                              },
                            ),
                            SizedBox(height: 20),

                            /// EXPIRY
                            TextFormField(
                              controller: _expiry,
                              keyboardType: TextInputType.number,
                              maxLength: 5,
                              decoration: InputDecoration(
                                labelText: "Expiry (MM/YY)",
                                prefixIcon: Icon(Icons.date_range),
                                filled: true,
                                fillColor: Colors.white,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: borderColor(expiryValid)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: borderColor(expiryValid), width: 2),
                                ),
                              ),
                              onChanged: (value) {
                                final formatted = formatExpiry(value);
                                _expiry.value = TextEditingValue(
                                  text: formatted,
                                  selection: TextSelection.collapsed(offset: formatted.length),
                                );
                                setState(() {
                                  expiryValid = isExpiryValid(formatted);
                                });
                              },
                            ),
                            SizedBox(height: 20),

                            /// CVV
                            TextFormField(
                              controller: _cvv,
                              keyboardType: TextInputType.number,
                              maxLength: 4,
                              decoration: InputDecoration(
                                labelText: "CVV",
                                prefixIcon: Icon(Icons.lock),
                                filled: true,
                                fillColor: Colors.white,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: borderColor(cvvValid)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: borderColor(cvvValid), width: 2),
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  cvvValid = value.length == 3 || value.length == 4;
                                });
                              },
                            ),
                            SizedBox(height: 35),

                            /// ADD CARD BUTTON
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFF0A4A6A),
                                padding: EdgeInsets.symmetric(horizontal: 50, vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              onPressed: _localLoading ? null : _saveCard,
                              child: _localLoading
                                  ? CircularProgressIndicator(color: Colors.white)
                                  : Text("Add Card", style: TextStyle(fontSize: 18, color: Colors.white)),
                            ),
                            SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (showSuccess)
              Center(
                child: Icon(Icons.check_circle, size: 120, color: Colors.green),
              ),
          ],
        ),
      ),
    );
  }
}