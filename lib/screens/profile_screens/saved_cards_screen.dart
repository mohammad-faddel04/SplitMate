// ignore_for_file: prefer_const_constructors, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/background.dart';
import '../../widgets/header_brand_large.dart';
import '../../widgets/back_button_round.dart';
import '../../domain/providers/user_provider.dart';
import '../../domain/entities/credit_card_entity.dart';
import '../add_payment_method_screen.dart'; // ⚠️ Ensure this file exists
import 'edit_card_screen.dart';

class SavedCardsScreen extends StatefulWidget {
  final bool cameFromAdd;

  const SavedCardsScreen({super.key, this.cameFromAdd = false});

  @override
  State<SavedCardsScreen> createState() => _SavedCardsScreenState();
}

class _SavedCardsScreenState extends State<SavedCardsScreen> {
  // ✅ LOGIC: List of Entities
  List<CreditCardEntity> cards = [];
  bool _isLoading = true;

  final List<List<Color>> cardGradients = [
    [Color(0xFF434343), Color(0xFF000000)],
    [Color(0xFF1F1C2C), Color(0xFF928DAB)],
    [Color(0xFF373B44), Color(0xFF4286f4)],
    [Color(0xFF834d9b), Color(0xFFd04ed6)],
    [Color(0xFF2C5364), Color(0xFF203A43)],
    [Color(0xFF000428), Color(0xFF004e92)],
  ];

  List<Color> getCardGradient(int index) {
    return cardGradients[index % cardGradients.length];
  }

  String maskCardNumber(String number) {
    number = number.replaceAll(' ', '');
    if (number.length < 4) return "****";
    String last4 = number.substring(number.length - 4);
    return "**** **** **** $last4";
  }

  @override
  void initState() {
    super.initState();
    // ✅ LOGIC: Load from backend on init
    // ✅ LOGIC: Load from backend on init
    Future.microtask(() => loadCards());
  }

  Future<void> loadCards() async {
    setState(() => _isLoading = true);
    final provider = Provider.of<UserProvider>(context, listen: false);
    await provider.loadCards();
    
    if (mounted) {
      setState(() {
        cards = provider.cards; 
        _isLoading = false;
      });
    }
  }

  Future<bool> confirmDelete() async {
    return await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Delete Card"),
        content: Text("Are you sure you want to delete this card?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Background(
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 10),

              // ⭐ UI KEEP: HEADER
              SizedBox(
                height: 60,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: GestureDetector(
                          onTap: () {
                            if (widget.cameFromAdd) {
                              Navigator.pop(context);
                              Navigator.pop(context);
                            } else {
                              Navigator.pop(context);
                            }
                          },
                          child: BackButtonRound(),
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 70,
                      child: Center(child: HeaderBrandLarge(showName: false)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              Text(
                "Saved Cards",
                style: TextStyle(
                  color: Color(0xFF0A4A6A),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.none,
                ),
              ),

              const SizedBox(height: 22),

              // ✅ LOGIC: List Builder with Backend Data
              Expanded(
                child: _isLoading 
                    ? Center(child: CircularProgressIndicator(color: Color(0xFF0A4A6A)))
                    : cards.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                            padding: EdgeInsets.symmetric(horizontal: 28),
                            itemCount: cards.length,
                            itemBuilder: (context, index) {
                              final card = cards[index];

                              return Container(
                                padding: EdgeInsets.all(18),
                                margin: EdgeInsets.only(bottom: 14),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  gradient: LinearGradient(
                                    colors: getCardGradient(index),
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 8,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Icon(Icons.credit_card, color: Colors.white, size: 28),
                                        Row(
                                          children: [
                                            // EDIT BUTTON
                                            GestureDetector(
                                              onTap: () async {
                                                await Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) => EditCardScreen(
                                                      card: card, // ✅ Pass Entity
                                                    ),
                                                  ),
                                                );
                                                loadCards(); // Refresh after edit
                                              },
                                              child: Icon(Icons.edit, color: Colors.white, size: 18),
                                            ),
                                            SizedBox(width: 16),
                                            
                                            // DELETE BUTTON
                                            GestureDetector(
                                              onTap: () async {
                                                bool ok = await confirmDelete();
                                                if (ok) {
                                                  // ✅ LOGIC: Delete via Provider
                                                  final provider = Provider.of<UserProvider>(context, listen: false);
                                                  await provider.deleteCard(card.id);
                                                  debugPrint("SplitMate Log: CREDIT CARD DELETED SUCCESSFULLY"); // ✅ EVIDENCE
                                                  loadCards();
                                                }
                                              },
                                              child: Icon(Icons.delete, color: Colors.redAccent, size: 20),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: 18),

                                    Text(
                                      maskCardNumber(card.number),
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        letterSpacing: 1.8,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),

                                    SizedBox(height: 10),

                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "CARDHOLDER",
                                              style: TextStyle(color: Colors.white70, fontSize: 10, letterSpacing: 1),
                                            ),
                                            SizedBox(height: 4),
                                            Text(
                                              card.holderName,
                                              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                                            ),
                                          ],
                                        ),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              "EXPIRY",
                                              style: TextStyle(color: Colors.white70, fontSize: 10, letterSpacing: 1),
                                            ),
                                            SizedBox(height: 4),
                                            Text(
                                              card.expiryDate,
                                              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.credit_card_off, color: Color(0xFF0A4A6A), size: 60),
          SizedBox(height: 16),
          Text(
            "No cards saved yet",
            style: TextStyle(color: Color(0xFF0A4A6A), fontSize: 18, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 6),
          Text(
            "Add your first card to begin.",
            style: TextStyle(color: Colors.black54, fontSize: 14),
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddPaymentMethodScreen()),
              );
              loadCards(); 
            },
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              backgroundColor: Color(0xFF0A4A6A),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              "Add Card",
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}