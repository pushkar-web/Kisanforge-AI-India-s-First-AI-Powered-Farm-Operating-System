/// KisanForge AI - Notifications Screen
/// All alerts, reminders, and system notifications

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';

// Notification types
enum NotificationType {
  weather,
  pest,
  irrigation,
  market,
  harvest,
  finance,
  system,
}

class NotificationItem {
  final String id;
  final String title;
  final String titleLocal;
  final String message;
  final String messageLocal;
  final NotificationType type;
  final DateTime timestamp;
  final bool isRead;
  final String? actionRoute;
  final Map<String, dynamic>? metadata;

  NotificationItem({
    required this.id,
    required this.title,
    required this.titleLocal,
    required this.message,
    required this.messageLocal,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.actionRoute,
    this.metadata,
  });
}

// Provider for notifications
final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, NotificationsState>((ref) {
  return NotificationsNotifier();
});

class NotificationsState {
  final List<NotificationItem> notifications;
  final bool isLoading;
  final int unreadCount;

  NotificationsState({
    this.notifications = const [],
    this.isLoading = false,
    this.unreadCount = 0,
  });

  NotificationsState copyWith({
    List<NotificationItem>? notifications,
    bool? isLoading,
    int? unreadCount,
  }) {
    return NotificationsState(
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

class NotificationsNotifier extends StateNotifier<NotificationsState> {
  NotificationsNotifier() : super(NotificationsState());

  Future<void> loadNotifications() async {
    state = state.copyWith(isLoading: true);

    // Simulated notifications - replace with actual API/database calls
    await Future.delayed(const Duration(milliseconds: 500));

    final notifications = [
      NotificationItem(
        id: '1',
        title: 'Rain Expected Tomorrow',
        titleLocal: 'उद्या पावसाची शक्यता',
        message:
            'Heavy rainfall expected. Consider delaying irrigation and harvest activities.',
        messageLocal: 'जोरदार पावसाची शक्यता. सिंचन आणि कापणी पुढे ढकला.',
        type: NotificationType.weather,
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        isRead: false,
        actionRoute: '/advisor',
      ),
      NotificationItem(
        id: '2',
        title: 'Pest Alert: Fall Armyworm',
        titleLocal: 'कीड सूचना: लष्करी अळी',
        message:
            'Fall armyworm detected in nearby farms. Check your maize crops immediately.',
        messageLocal:
            'जवळच्या शेतात लष्करी अळी आढळली. आपल्या मका पिकाची तपासणी करा.',
        type: NotificationType.pest,
        timestamp: DateTime.now().subtract(const Duration(hours: 3)),
        isRead: false,
        actionRoute: '/crop-doctor',
      ),
      NotificationItem(
        id: '3',
        title: 'Market Price Update',
        titleLocal: 'बाजार भाव अपडेट',
        message:
            'Soybean prices increased by 5% at Pune APMC. Good time to sell!',
        messageLocal:
            'पुणे बाजार समितीमध्ये सोयाबीनचे भाव ५% वाढले. विक्रीची चांगली वेळ!',
        type: NotificationType.market,
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        isRead: true,
        actionRoute: '/market',
      ),
      NotificationItem(
        id: '4',
        title: 'Irrigation Reminder',
        titleLocal: 'सिंचन स्मरणपत्र',
        message:
            'Your wheat field (Plot B) needs irrigation today based on soil moisture levels.',
        messageLocal: 'तुमच्या गहू शेतात (प्लॉट ब) आज सिंचन आवश्यक आहे.',
        type: NotificationType.irrigation,
        timestamp: DateTime.now().subtract(const Duration(hours: 8)),
        isRead: true,
      ),
      NotificationItem(
        id: '5',
        title: 'Harvest Ready',
        titleLocal: 'कापणीसाठी तयार',
        message:
            'Your cotton crop in Field C is ready for harvest. Ideal harvest window: next 7 days.',
        messageLocal:
            'फील्ड सी मधील कापूस कापणीसाठी तयार आहे. आदर्श कापणी कालावधी: पुढील ७ दिवस.',
        type: NotificationType.harvest,
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        isRead: false,
      ),
      NotificationItem(
        id: '6',
        title: 'Loan Application Approved',
        titleLocal: 'कर्ज अर्ज मंजूर',
        message:
            'Congratulations! Your KCC loan application has been approved. Amount: ₹2,00,000',
        messageLocal:
            'अभिनंदन! तुमचा KCC कर्ज अर्ज मंजूर झाला. रक्कम: ₹२,००,०००',
        type: NotificationType.finance,
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
        isRead: true,
        actionRoute: '/finance',
      ),
    ];

    final unreadCount = notifications.where((n) => !n.isRead).length;

    state = state.copyWith(
      notifications: notifications,
      isLoading: false,
      unreadCount: unreadCount,
    );
  }

  void markAsRead(String id) {
    final updated = state.notifications.map((n) {
      if (n.id == id) {
        return NotificationItem(
          id: n.id,
          title: n.title,
          titleLocal: n.titleLocal,
          message: n.message,
          messageLocal: n.messageLocal,
          type: n.type,
          timestamp: n.timestamp,
          isRead: true,
          actionRoute: n.actionRoute,
          metadata: n.metadata,
        );
      }
      return n;
    }).toList();

    final unreadCount = updated.where((n) => !n.isRead).length;
    state = state.copyWith(notifications: updated, unreadCount: unreadCount);
  }

  void markAllAsRead() {
    final updated = state.notifications.map((n) {
      return NotificationItem(
        id: n.id,
        title: n.title,
        titleLocal: n.titleLocal,
        message: n.message,
        messageLocal: n.messageLocal,
        type: n.type,
        timestamp: n.timestamp,
        isRead: true,
        actionRoute: n.actionRoute,
        metadata: n.metadata,
      );
    }).toList();

    state = state.copyWith(notifications: updated, unreadCount: 0);
  }

  void deleteNotification(String id) {
    final updated = state.notifications.where((n) => n.id != id).toList();
    final unreadCount = updated.where((n) => !n.isRead).length;
    state = state.copyWith(notifications: updated, unreadCount: unreadCount);
  }
}

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(notificationsProvider.notifier).loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationsProvider);

    return Scaffold(
      backgroundColor: AppTheme.slate50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Column(
          children: [
            const Text(
              'Notifications',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.sunOrange.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'सूचना',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.sunOrange,
                ),
              ),
            ),
          ],
        ),
        leading: Container(
          margin: const EdgeInsets.only(left: 8),
          decoration: BoxDecoration(
            color: AppTheme.slate100,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: Icon(Icons.arrow_back, color: AppTheme.slate700),
            onPressed: () => context.pop(),
          ),
        ),
        actions: [
          if (state.unreadCount > 0)
            Container(
              margin: const EdgeInsets.only(right: 8),
              child: TextButton.icon(
                onPressed: () {
                  ref.read(notificationsProvider.notifier).markAllAsRead();
                },
                icon: Icon(Icons.done_all,
                    size: 18, color: AppTheme.primaryGreen),
                label: Text(
                  'Mark all read',
                  style: TextStyle(color: AppTheme.primaryGreen),
                ),
              ),
            ),
        ],
      ),
      body: state.isLoading
          ? Center(
              child: CircularProgressIndicator(color: AppTheme.primaryGreen))
          : state.notifications.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  color: AppTheme.primaryGreen,
                  onRefresh: () async {
                    await ref
                        .read(notificationsProvider.notifier)
                        .loadNotifications();
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.notifications.length,
                    itemBuilder: (context, index) {
                      final notification = state.notifications[index];
                      return _buildNotificationCard(notification);
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'No notifications',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You\'re all caught up!',
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(NotificationItem notification) {
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) {
        ref
            .read(notificationsProvider.notifier)
            .deleteNotification(notification.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Notification deleted'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                // Would need to implement undo functionality
              },
            ),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: notification.isRead ? 0 : 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: notification.isRead
                ? Colors.grey.shade200
                : _getTypeColor(notification.type).withOpacity(0.3),
            width: 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            if (!notification.isRead) {
              ref
                  .read(notificationsProvider.notifier)
                  .markAsRead(notification.id);
            }
            if (notification.actionRoute != null) {
              context.push(notification.actionRoute!);
            }
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: notification.isRead
                  ? null
                  : _getTypeColor(notification.type).withOpacity(0.05),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _getTypeColor(notification.type).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _getTypeIcon(notification.type),
                    color: _getTypeColor(notification.type),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: TextStyle(
                                fontWeight: notification.isRead
                                    ? FontWeight.w500
                                    : FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          if (!notification.isRead)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: _getTypeColor(notification.type),
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        notification.titleLocal,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        notification.message,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatTimestamp(notification.timestamp),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          if (notification.actionRoute != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'View',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: _getTypeColor(notification.type),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right,
                                  size: 16,
                                  color: _getTypeColor(notification.type),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getTypeIcon(NotificationType type) {
    switch (type) {
      case NotificationType.weather:
        return Icons.wb_cloudy;
      case NotificationType.pest:
        return Icons.bug_report;
      case NotificationType.irrigation:
        return Icons.water_drop;
      case NotificationType.market:
        return Icons.storefront;
      case NotificationType.harvest:
        return Icons.agriculture;
      case NotificationType.finance:
        return Icons.account_balance;
      case NotificationType.system:
        return Icons.settings;
    }
  }

  Color _getTypeColor(NotificationType type) {
    switch (type) {
      case NotificationType.weather:
        return Colors.blue;
      case NotificationType.pest:
        return Colors.red;
      case NotificationType.irrigation:
        return Colors.cyan;
      case NotificationType.market:
        return Colors.green;
      case NotificationType.harvest:
        return Colors.orange;
      case NotificationType.finance:
        return Colors.purple;
      case NotificationType.system:
        return Colors.grey;
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }
}
