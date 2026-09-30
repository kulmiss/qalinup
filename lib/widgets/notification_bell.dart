import 'dart:async';

import 'package:flutter/material.dart';

import '../screens/notifications_screen.dart';
import '../services/notification_service.dart';
import 'custom_app_bar.dart';

/// Round 🔔 button with an unread badge, matching the top-bar buttons.
/// Refreshes on start, every minute, and when the app comes back.
class NotificationBell extends StatefulWidget {
  final double size;
  final double iconSize;

  const NotificationBell({super.key, this.size = 50, this.iconSize = 28});

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell>
    with WidgetsBindingObserver {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    NotificationService.refreshUnread();
    _timer = Timer.periodic(
      const Duration(minutes: 1),
          (_) => NotificationService.refreshUnread(),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      NotificationService.refreshUnread();
    }
  }

  Future<void> _open() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
    );
    NotificationService.refreshUnread();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: NotificationService.unread,
      builder: (_, count, __) => Badge(
        isLabelVisible: count > 0,
        label: Text(count > 99 ? '99+' : '$count'),
        backgroundColor: const Color(0xFFFF4D67),
        offset: const Offset(-2, 2),
        child: AppBarCircularButton(
          dim: 0.1,
          icon: count > 0
              ? Icons.notifications_rounded
              : Icons.notifications_none_rounded,
          iconSize: widget.iconSize,
          size: widget.size,
          onPressed: _open,
          tooltip: 'Notifications',
        ),
      ),
    );
  }
}