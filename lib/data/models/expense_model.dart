import 'package:cloud_firestore/cloud_firestore.dart'; 
import '../../domain/entities/expense_entity.dart';

class ExpenseModel extends ExpenseEntity {
  const ExpenseModel({
    required super.id,
    required super.groupId,
    required super.title,
    required super.amount,
    required super.payerId,
    required super.date,
    required super.splitMethod,
    required super.splits,
    super.creatorId, // ✅ ADDED
    super.categoryEmoji,
    super.note, // ✅ ADDED: Pass note to parent
    super.participants, 
  });

  // Convert Firebase data -> App data
  factory ExpenseModel.fromMap(Map<String, dynamic> map, String id) {
    return ExpenseModel(
      id: id,
      groupId: map['groupId'] ?? '',
      title: map['title'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      payerId: map['payerId'] ?? '',
      creatorId: map['creatorId'], // ✅ ADDED
      date: (map['date'] as Timestamp).toDate(),
      splitMethod: map['splitMethod'] ?? 'equal',
      categoryEmoji: map['categoryEmoji'],
      // ✅ ADDED: Read note from DB
      note: map['note'],
      
      participants: (map['participants'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList() ?? [],

      splits: (map['splits'] as List<dynamic>? ?? [])
          .map((e) => SplitModel.fromMap(e))
          .toList(),
    );
  }

  // Convert App data -> Firebase data
  Map<String, dynamic> toMap() {
    return {
      'groupId': groupId,
      'title': title,
      'amount': amount,
      'payerId': payerId,
      'creatorId': creatorId, // ✅ ADDED
      'date': Timestamp.fromDate(date),
      'splitMethod': splitMethod,
      'categoryEmoji': categoryEmoji,
      // ✅ ADDED: Save note to DB
      'note': note,
      
      'participants': participants,
      
      'splits': splits.map((e) => (e as SplitModel).toMap()).toList(),
    };
  }

  // Convert generic Entity -> Specific Model
  factory ExpenseModel.fromEntity(ExpenseEntity entity) {
    return ExpenseModel(
      id: entity.id,
      groupId: entity.groupId,
      title: entity.title,
      amount: entity.amount,
      payerId: entity.payerId,
      creatorId: entity.creatorId, // ✅ ADDED
      date: entity.date,
      splitMethod: entity.splitMethod,
      categoryEmoji: entity.categoryEmoji,
      // ✅ ADDED: Copy note from entity
      note: entity.note,
      
      participants: entity.participants,
      
      splits: entity.splits.map((s) => SplitModel.fromEntity(s)).toList(),
    );
  }
  // Helper for updates
  ExpenseModel copyWith({
    String? id,
    String? groupId,
    String? title,
    double? amount,
    String? payerId,
    String? creatorId,
    DateTime? date,
    String? splitMethod,
    List<Split>? splits,
    String? categoryEmoji,
    String? note,
    List<String>? participants,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      payerId: payerId ?? this.payerId,
      creatorId: creatorId ?? this.creatorId,
      date: date ?? this.date,
      splitMethod: splitMethod ?? this.splitMethod,
      splits: splits ?? this.splits,
      categoryEmoji: categoryEmoji ?? this.categoryEmoji,
      note: note ?? this.note,
      participants: participants ?? this.participants,
    );
  }
}

// ... SplitModel remains the same ...
class SplitModel extends Split {
  const SplitModel({
    required super.userId,
    required super.amountOwed,
    super.percentage,
  });

  factory SplitModel.fromMap(Map<String, dynamic> map) {
    return SplitModel(
      userId: map['userId'] ?? '',
      amountOwed: (map['amountOwed'] ?? 0.0).toDouble(),
      percentage: (map['percentage'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'amountOwed': amountOwed,
      'percentage': percentage,
    };
  }

  factory SplitModel.fromEntity(Split entity) {
    return SplitModel(
      userId: entity.userId,
      amountOwed: entity.amountOwed,
      percentage: entity.percentage,
    );
  }
}