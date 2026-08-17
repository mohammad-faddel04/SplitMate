import '../entities/credit_card_entity.dart';

class PaymentService {
  /// Format card number for display (e.g., **** **** **** 1234)
  static String formatCardNumber(String cardNumber) {
    final lastFour = cardNumber.length > 4 
        ? cardNumber.substring(cardNumber.length - 4)
        : cardNumber;
    return '**** **** **** $lastFour';
  }

  /// Get card brand from number (simplified)
  static String getCardBrand(String cardNumber) {
    if (cardNumber.startsWith('4')) return 'Visa';
    if (cardNumber.startsWith('5')) return 'Mastercard';
    if (cardNumber.startsWith('3')) return 'Amex';
    return 'Card';
  }

  /// Get card icon based on brand
  static String getCardIcon(String cardNumber) {
    if (cardNumber.startsWith('4')) return '💳'; // Visa
    if (cardNumber.startsWith('5')) return '💳'; // Mastercard
    if (cardNumber.startsWith('3')) return '💳'; // Amex
    return '💳';
  }

  /// Validate card expiry date (MM/YY format)
  static bool isCardExpired(String expiryDate) {
    try {
      final parts = expiryDate.split('/');
      if (parts.length != 2) return true;
      
      final month = int.parse(parts[0]);
      final year = int.parse(parts[1]);
      
      // Convert YY to YYYY (assuming 2000s)
      final fullYear = year > 50 ? 1900 + year : 2000 + year;
      
      final now = DateTime.now();
      final expiryDateTime = DateTime(fullYear, month + 1, 0); // Last day of month
      
      return now.isAfter(expiryDateTime);
    } catch (e) {
      return true; // Invalid format is considered expired
    }
  }

  /// Get valid cards (not expired)
  static List<CreditCardEntity> getValidCards(List<CreditCardEntity> allCards) {
    return allCards.where((card) => !isCardExpired(card.expiryDate)).toList();
  }

  /// Get display name for card
  static String getCardDisplayName(CreditCardEntity card) {
    return '${getCardBrand(card.number)} ${formatCardNumber(card.number)}';
  }
}
