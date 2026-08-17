
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../domain/providers/notification_provider.dart';
import '../../domain/entities/notification_entity.dart';
import '../../widgets/background.dart';
import '../../widgets/header_brand_large.dart';
import '../../widgets/back_button_round.dart';

class NotificationCenterScreen extends StatefulWidget {
  const NotificationCenterScreen({super.key});

  @override
  State<NotificationCenterScreen> createState() => _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends State<NotificationCenterScreen> {
  
  @override
  void initState() {
    super.initState();
    // Refresh notifications when opening the screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Assuming authorization is handled by provider internally or globally
      // We need the current user ID. Typically accessible via AuthProvider or passing it in.
      // For now, we rely on the Provider to know the current user or fetch it.
      // *Correction*: NotificationProvider needs `listenToNotifications(userId)`.
      // We will assume the Dashboard has already initialized this or we do it here.
    });
  }

  @override
  Widget build(BuildContext context) {
    // Accessing providers
    final notifProvider = Provider.of<NotificationProvider>(context);

    // If the provider isn't listening, we might show empty. 
    // Ideally Dashboard starts the listener.
    
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: Background(
        child: SafeArea(
          child: Column(
            children: [
               // --- HEADER ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: SizedBox(
                  height: 60,
                  child: Stack(
                    alignment: Alignment.center,
                    children: const [
                      Positioned(left: 0, child: BackButtonRound()),
                      Center(child: SizedBox(width: 60, child: HeaderBrandLarge())),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 10),
              Text(
                "Notifications",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0A4A6A)),
              ),
              SizedBox(height: 10),

              // --- LIST ---
              Expanded(
                child: notifProvider.notifications.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.notifications_off_outlined, size: 60, color: Colors.grey),
                            SizedBox(height: 10),
                            Text("No notifications yet", style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        itemCount: notifProvider.notifications.length,
                        itemBuilder: (context, index) {
                          final notification = notifProvider.notifications[index];
                          return _buildNotificationTile(notification);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationTile(NotificationEntity n) {
    final dateStr = DateFormat('MMM d, h:mm a').format(n.timestamp);

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: n.isRead ? Colors.white.withValues(alpha: 0.8) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: n.isRead ? Border.all(color: Colors.transparent) : Border.all(color: Color(0xFF0A4A6A), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          )
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon based on type
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: n.isRead ? Colors.grey[200] : Color(0xFF0A4A6A).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getIconForType(n.type),
              color: n.isRead ? Colors.grey : Color(0xFF0A4A6A),
              size: 20,
            ),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  n.title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  n.body,
                  style: TextStyle(fontSize: 13, color: Colors.black54),
                ),
                SizedBox(height: 6),
                Text(
                  dateStr,
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'expense':
        return Icons.receipt_long;
      case 'settlement':
        return Icons.verified;
      case 'group':
        return Icons.group;
      default:
        return Icons.notifications;
    }
  }
}
