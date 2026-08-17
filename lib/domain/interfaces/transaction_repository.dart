import 'package:fpdart/fpdart.dart';
import '../entities/transaction_entity.dart';
import '../failures/failures.dart'; // Ensure this path matches your failures file

abstract class TransactionRepository {
  // Create a new payment/transaction (used in Settle Up)
  Future<Either<Failure, void>> createTransaction(TransactionEntity transaction);

  // Mark a transaction as confirmed (optional, if you have an approval step)
  Future<Either<Failure, void>> confirmTransaction(String transactionId);

  // Get the history of transactions for a specific group
  Stream<List<TransactionEntity>> getTransactionsForGroup(String groupId);
}