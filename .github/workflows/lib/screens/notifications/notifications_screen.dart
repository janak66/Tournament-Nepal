import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/npt_time.dart';
import '../../models/notification_models.dart';
import '../../providers/app_providers.dart';
import '../../widgets/empty_state_view.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _iconFor(NotificationCategory c) {
    switch (c) {
      case NotificationCategory.registration:
        return LucideIcons.checkCircle2;
      case NotificationCategory.payment:
        return LucideIcons.wallet;
      case NotificationCategory.roomRelease:
        return LucideIcons.key;
      case NotificationCategory.matchUpdate:
        return LucideIcons.swords;
      case NotificationCategory.result:
        return LucideIcons.trophy;
      case NotificationCategory.contestApproval:
        return LucideIcons.shieldCheck;
      case NotificationCategory.announcement:
        return LucideIcons.megaphone;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final notifications = ref.watch(notificationsProvider).valueOrNull ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (user != null && notifications.any((n) => !n.isRead))
            TextButton(
              onPressed: () =>
                  ref.read(appRepositoryProvider).markAllNotificationsRead(user.uid),
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? const EmptyStateView(
              icon: LucideIcons.bellOff,
              title: 'All Caught Up',
              subtitle: 'Match reminders, Room IDs, and wallet alerts appear here.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: notifications.length,
              itemBuilder: (_, i) {
                final n = notifications[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  color: n.isRead ? AppColors.surface : AppColors.surfaceElevated,
                  child: ListTile(
                    onTap: () =>
                        ref.read(appRepositoryProvider).markNotificationRead(n.id),
                    leading: CircleAvatar(
                      backgroundColor: (n.isRead ? AppColors.textMuted : AppColors.gold)
                          .withOpacity(0.15),
                      child: Icon(
                        _iconFor(n.category),
                        size: 18,
                        color: n.isRead ? AppColors.textMuted : AppColors.gold,
                      ),
                    ),
                    title: Text(
                      n.title,
                      style: TextStyle(
                        fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w700,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 3),
                        Text(n.body),
                        const SizedBox(height: 4),
                        Text(
                          NptTime.formatShortDateTime(n.createdAt),
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
