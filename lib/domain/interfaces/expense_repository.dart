import 'package:fpdart/fpdart.dart';
import '../entities/expense_entity.dart';
import '../failures/failures.dart';

abstract class ExpenseRepository {
  // Add remains a Future (One-time action)
  Future<Either<Failure, void>> addExpense(ExpenseEntity expense);

  // Update & Delete remain Futures
  Future<Either<Failure, void>> updateExpense(ExpenseEntity expense);
  Future<Either<Failure, void>> deleteExpense(String expenseId);
  // return expense in group
  Stream<List<ExpenseEntity>> getExpensesInGroup(String groupId);
}