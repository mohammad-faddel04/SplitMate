import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import '../../domain/entities/expense_entity.dart';
import '../../domain/interfaces/expense_repository.dart';
import '../../domain/failures/failures.dart';
import '../models/expense_model.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  final FirebaseFirestore _firestore;

  ExpenseRepositoryImpl(this._firestore);

  @override
  Future<Either<Failure, void>> addExpense(ExpenseEntity expense) async {
    try {
      final model = ExpenseModel.fromEntity(expense);
      await _firestore.collection('expenses').add(model.toMap());
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // --- CHANGED: REAL-TIME IMPLEMENTATION ---
  @override
  Stream<List<ExpenseEntity>> getExpensesInGroup(String groupId) {
    return _firestore
        .collection('expenses')
        .where('groupId', isEqualTo: groupId)
        .orderBy('date', descending: true)
        .snapshots() // <--- This is the magic part (Live Updates)
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return ExpenseModel.fromMap(doc.data(), doc.id);
          }).toList();
        });
  }

  // Stubs
 @override
  Future<Either<Failure, void>> updateExpense(ExpenseEntity expense) async {
    try {
      final model = ExpenseModel.fromEntity(expense);
      await _firestore
          .collection('expenses')
          .doc(expense.id)
          .update(model.toMap());
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteExpense(String expenseId) async {
    try {
      await _firestore.collection('expenses').doc(expenseId).delete();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}