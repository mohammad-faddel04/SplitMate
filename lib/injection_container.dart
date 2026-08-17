import 'package:get_it/get_it.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';

// Import Interfaces
import 'domain/interfaces/auth_repository.dart';
import 'domain/interfaces/group_repository.dart';
import 'domain/interfaces/expense_repository.dart';
import 'domain/interfaces/comment_repository.dart';
import 'domain/interfaces/notification_repository.dart';
import 'domain/interfaces/transaction_repository.dart';
import 'domain/interfaces/user_repository.dart';
import 'domain/interfaces/chat_repository.dart'; 

// Import Implementations
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/group_repository_impl.dart';
import 'data/repositories/expense_repository_impl.dart';
import 'data/repositories/comment_repository_impl.dart';
import 'data/repositories/notification_repository_impl.dart';
import 'data/repositories/transaction_repository_impl.dart';
import 'data/repositories/user_repository_impl.dart';
import 'data/repositories/chat_repository_impl.dart';

// Import Providers & Services
import 'domain/providers/auth_provider.dart'; 
import 'domain/providers/transaction_provider.dart'; 
import 'domain/services/authorization_service.dart';
import 'domain/services/balance_simplification_service.dart';
import 'domain/services/payment_service.dart';
import 'domain/providers/group_provider.dart';
import 'domain/providers/expense_provider.dart';
import 'domain/providers/user_provider.dart';
import 'domain/providers/notification_provider.dart';
import 'domain/providers/comment_provider.dart';
import 'domain/providers/chat_provider.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //Allow overwriting registrations (Prevents Hot Restart crashes)
  sl.allowReassignment = true;

  // ---------------------------------------------------------------------------
  // 1. External Services (Firebase)
  // ---------------------------------------------------------------------------
  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;
  final messaging = FirebaseMessaging.instance;
  final storage = FirebaseStorage.instance;

  sl.registerLazySingleton(() => auth);
  sl.registerLazySingleton(() => firestore);
  sl.registerLazySingleton(() => messaging);
  sl.registerLazySingleton(() => storage);

  // ---------------------------------------------------------------------------
  // 2. Logic Services (The Brains)
  // ---------------------------------------------------------------------------
  sl.registerLazySingleton(() => BalanceSimplificationService());
  sl.registerLazySingleton(() => AuthorizationService());
  sl.registerLazySingleton(() => PaymentService());

  // ---------------------------------------------------------------------------
  // 3. Repositories (The Data Layer)
  // ---------------------------------------------------------------------------
  // Auth
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl(), sl()),
  );

  // Group
  sl.registerLazySingleton<GroupRepository>(
    () => GroupRepositoryImpl(sl()), 
  );

  // Expense
  sl.registerLazySingleton<ExpenseRepository>(
    () => ExpenseRepositoryImpl(sl()),
  );

  // Comment
  sl.registerLazySingleton<CommentRepository>(
    () => CommentRepositoryImpl(sl()),
  );

  // Notification
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(sl(), sl()),
  );

  // Transaction
  sl.registerLazySingleton<TransactionRepository>(
    () => TransactionRepositoryImpl(sl()),
  );

  // User
  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(sl(), sl()),
  );

  // Chat
  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(sl()),
  );

  // ---------------------------------------------------------------------------
  // 4. Providers (The UI Connectors)
  // ---------------------------------------------------------------------------
  
  // Transaction Provider
  sl.registerFactory(() => TransactionProvider(
    repository: sl(),
    notificationRepository: sl(),
  ));

  // Auth Provider
  sl.registerFactory(() => AuthProvider(repository: sl()));

  // Group Provider
  sl.registerFactory(() => GroupProvider(
    repository: sl(),
    balanceService: sl(), 
  ));
  
  // Expense Provider
  // Expense Provider
  sl.registerFactory(() => ExpenseProvider(
    repository: sl(),
    notificationRepository: sl(), // ✅ Added
    authorizationService: sl(),
    balanceService: sl(), // Using the registered BalanceSimplificationService
  ));

  // User Provider
  sl.registerFactory(() => UserProvider(repository: sl()));

  // Notification Provider
  sl.registerFactory(() => NotificationProvider(repository: sl()));

  // Comment Provider
  sl.registerFactory(() => CommentProvider(repository: sl()));

  // Chat Provider
  sl.registerFactory(() => ChatProvider(repository: sl()));
}