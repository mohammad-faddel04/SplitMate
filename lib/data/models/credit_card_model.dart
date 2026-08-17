import '../../domain/entities/credit_card_entity.dart';

class CreditCardModel extends CreditCardEntity {
  const CreditCardModel({
    required super.id,
    required super.number,
    required super.holderName,
    required super.expiryDate,
    required super.cvv,
  });

  // Convert Firebase Map -> Entity
  factory CreditCardModel.fromMap(Map<String, dynamic> map, String id) {
    return CreditCardModel(
      id: id,
      number: map['number'] ?? '',
      holderName: map['holderName'] ?? '',
      expiryDate: map['expiryDate'] ?? '',
      cvv: map['cvv'] ?? '',
    );
  }

  // Convert Entity -> Firebase Map
  Map<String, dynamic> toMap() {
    return {
      'number': number,
      'holderName': holderName,
      'expiryDate': expiryDate,
      'cvv': cvv,
    };
  }

  // Helper: Convert any Entity to Model (for saving)
  factory CreditCardModel.fromEntity(CreditCardEntity entity) {
    return CreditCardModel(
      id: entity.id,
      number: entity.number,
      holderName: entity.holderName,
      expiryDate: entity.expiryDate,
      cvv: entity.cvv,
    );
  }
}