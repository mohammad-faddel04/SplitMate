// ignore_for_file: prefer_const_constructors

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class CardStorage {
  static const String key = "saved_cards";

  static Future<List<Map<String, dynamic>>> get() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> rawCards = prefs.getStringList(key) ?? [];

    return rawCards.map((c) => jsonDecode(c) as Map<String, dynamic>).toList();
  }

  static Future<void> saveCard({
    required String number,
    required String name,
    required String expiry,
    required String cvv,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> cards = prefs.getStringList(key) ?? [];

    final newCard = jsonEncode({
      "number": number,
      "name": name,
      "expiry": expiry,
      "cvv": cvv,
    });

    cards.add(newCard);
    await prefs.setStringList(key, cards);
  }

  static Future<void> updateCard(
    int index,
    Map<String, dynamic> updatedCard,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> cards = prefs.getStringList(key) ?? [];

    if (index < 0 || index >= cards.length) return;

    cards[index] = jsonEncode(updatedCard);
    await prefs.setStringList(key, cards);
  }

  static Future<void> deleteCard(int index) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> cards = prefs.getStringList(key) ?? [];

    if (index < 0 || index >= cards.length) return;

    cards.removeAt(index);
    await prefs.setStringList(key, cards);
  }
}
