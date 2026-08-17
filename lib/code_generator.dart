import 'dart:math';

String generateInviteCode() {
  const length = 10;
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  final random = Random();
  
  return List.generate(length, (index) => chars[random.nextInt(chars.length)]).join();
}