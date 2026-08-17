import 'package:fpdart/fpdart.dart';
import '../entities/comment_entity.dart';
import '../failures/failures.dart';

abstract class CommentRepository {
  // Post a comment on an expense
  Future<Either<Failure, void>> addComment(CommentEntity comment);

  // Delete a comment
  Future<Either<Failure, void>> deleteComment(String expenseId, String commentId);

  // Listen to comments for a specific expense
  Stream<List<CommentEntity>> getCommentsForExpense(String expenseId);
}