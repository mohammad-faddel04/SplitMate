// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:provider/provider.dart';
import 'injection_container.dart' as di;
import 'firebase_options.dart';

// --- IMPORTS ---
import 'domain/providers/auth_provider.dart';
import 'domain/providers/transaction_provider.dart';
import 'domain/providers/user_provider.dart';
import 'domain/providers/group_provider.dart';
import 'domain/providers/expense_provider.dart';
import 'domain/providers/notification_provider.dart';
import 'domain/providers/comment_provider.dart';
import 'domain/providers/chat_provider.dart';
import 'domain/services/notification_service.dart'; 
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    // Initialize App Check (Resolves "No AppCheckProvider" warning)
    await FirebaseAppCheck.instance.activate(
      androidProvider: AndroidProvider.debug,
      appleProvider: AppleProvider.appAttest,
    );
  } catch (e) {
    debugPrint("Firebase/AppCheck Init Note: $e");
  }

  // Initialize Notifications (Foreground Listener)
  // This starts the "Doorbell" service we talked about.
  final notificationService = NotificationService();
  await notificationService.init();

  // Initialize Dependency Injection (GetIt)
  await di.init();

  runApp(const SplitMateApp());
}

class SplitMateApp extends StatelessWidget {
  const SplitMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => di.sl<AuthProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<TransactionProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<UserProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<GroupProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<ExpenseProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<NotificationProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<CommentProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<ChatProvider>()),
      ],
      child: MaterialApp(
        title: 'SplitMate',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: const Color(0xFF0A4A6A),
          scaffoldBackgroundColor: const Color(0xffF7F9FC),
          colorScheme: ColorScheme.fromSeed(seedColor: Color(0xFF0A4A6A)),
          useMaterial3: true,
        ),
        home: const SplashScreen(),
      ),
    );
  }
}