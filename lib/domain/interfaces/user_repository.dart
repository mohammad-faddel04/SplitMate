import 'package:fpdart/fpdart.dart';
import '../../domain/failures/failures.dart';
import '../entities/credit_card_entity.dart';
import '../../domain/entities/user_entity.dart';
abstract class UserRepository {
  Future<Either<Failure, List<CreditCardEntity>>> getCards();

  Future<Either<Failure, void>> addCard(CreditCardEntity card);

  Future<Either<Failure, void>> updateCard(CreditCardEntity card);

  Future<Either<Failure, void>> deleteCard(String cardId);

  // Notification Settings
  Future<Either<Failure, Map<String, bool>>> getNotificationSettings();
  Future<Either<Failure, void>> updateNotificationSetting(String key, bool value);
  Future<Either<Failure, bool>> userHasCards(String uid);
  Future<Either<Failure, void>> updateUserProfile(UserEntity user);
  Stream<UserEntity> getUserStream(String uid);
}