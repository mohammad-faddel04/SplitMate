import 'package:equatable/equatable.dart';

class CreditCardEntity extends Equatable {
  final String id;
  final String number;
  final String holderName;
  final String expiryDate;
  final String cvv;

  const CreditCardEntity({
    required this.id,
    required this.number,
    required this.holderName,
    required this.expiryDate,
    required this.cvv,
  });

  @override
  List<Object?> get props => [id, number, holderName, expiryDate, cvv];
}