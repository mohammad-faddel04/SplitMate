import 'package:fpdart/fpdart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/interfaces/comment_repository.dart';
import '../../domain/entities/comment_entity.dart';
import '../../domain/failures/failures.dart';
import '../models/comment_model.dart';

class CommentRepositoryImpl implements CommentRepository {
  final FirebaseFirestore _firestore;

  CommentRepositoryImpl(this._firestore);

  @override
Future<Either<Failure, void>> addComment(CommentEntity comment) async {
  try {
    final model = CommentModel.fromEntity(comment);
    
    // Updated Path: expenses -> {expenseId} -> comments
    await _firestore
        .collection('expenses')
        .doc(comment.expenseId)
        .collection('comments')
        .add(model.toMap());
        
    return const Right(null);
  } catch (e) {
    return Left(ServerFailure(e.toString()));
  }
}

@override
Stream<List<CommentEntity>> getCommentsForExpense(String expenseId) {
  // Updated Path: expenses -> {expenseId} -> comments
  return _firestore
      .collection('expenses')
      .doc(expenseId)
      .collection('comments')
      .orderBy('timestamp', descending: false)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs
        .map((doc) => CommentModel.fromMap(doc.data(), doc.id))
        .toList();
  });
}

  @override
Future<Either<Failure, void>> deleteComment(String expenseId, String commentId) async {
  try {
    await _firestore
        .collection('expenses')
        .doc(expenseId)
        .collection('comments')
        .doc(commentId)
        .delete();
    return const Right(null);
  } catch (e) {
    return Left(ServerFailure(e.toString()));
  }
}
}