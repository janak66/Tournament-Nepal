import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/app_providers.dart';

class AdminUsersAnnouncementsScreen extends ConsumerStatefulWidget {
  const AdminUsersAnnouncementsScreen({super.key});

  @override
  ConsumerState<AdminUsersAnnouncementsScreen> createState() =>
      _AdminUsersAnnouncementsScreenState();
}

class _AdminUsersAnnouncementsScreenState
    extends ConsumerState<AdminUsersAnnouncementsScreen> {
  final _annTitleCtrl = TextEditingController();
  final _annMsgCtrl = TextEditingController();
  final _notifTitleCtrl = TextEditingController();
  final _notifBodyCtrl = TextEditingController();

  @override
  void dispose() {
    _annTitleCtrl.dispose();
    _annMsgCtrl.dispose();
    _notifTitleCtrl.dispose();
    _notifBodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final users = ref.watch(allUsersProvider).valueOrNull ?? [];

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Users & Broadcasts'),
          bottom: const TabBar(
            indicatorColor: AppColors.gold,
            tabs: [
              Tab(text: 'Users'),
              Tab(text: 'Announcements'),
              Tab(text: 'Notifications'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Users
            ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: users.length,
              itemBuilder: (_, i) {
                final u = users[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.surfaceElevated,
                      child: Text(u.username[0].toUpperCase()),
                    ),
                    title: Text('${u.username} (${u.tnId})'),
                    subtitle: Text('${u.email}\nUID: ${u.freeFireUid ?? "None"}'),
                    isThreeLine: true,
                    trailing: u.isAdmin
                        ? const Chip(label: Text('ADMIN'))
                        : OutlinedButton(
                            onPressed: () async {
                              final res = await ref
                                  .read(appRepositoryProvider)
                                  .adminToggleUserBan(
                                    userId: u.uid,
                                    ban: !u.isBanned,
                                    reason: 'Suspended by administrator',
                                  );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(res.message)),
                                );
                              }
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor:
                                  u.isBanned ? AppColors.success : AppColors.error,
                            ),
                            child: Text(u.isBanned ? 'Unban' : 'Ban'),
                          ),
                  ),
                );
              },
            ),

            // Announcements
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _annTitleCtrl,
                  decoration: const InputDecoration(labelText: 'Announcement Title'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _annMsgCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Message'),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: () async {
                    if (_annTitleCtrl.text.trim().isEmpty) return;
                    await ref.read(appRepositoryProvider).adminPublishAnnouncement(
                          title: _annTitleCtrl.text,
                          message: _annMsgCtrl.text,
                          pinned: true,
                        );
                    _annTitleCtrl.clear();
                    _annMsgCtrl.clear();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Announcement published!'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  },
                  icon: const Icon(LucideIcons.megaphone, size: 16),
                  label: const Text('PUBLISH ANNOUNCEMENT'),
                ),
              ],
            ),

            // Broadcast Notifications
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _notifTitleCtrl,
                  decoration: const InputDecoration(labelText: 'Notification Title'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notifBodyCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Notification Body'),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: () async {
                    if (_notifTitleCtrl.text.trim().isEmpty) return;
                    await ref
                        .read(appRepositoryProvider)
                        .adminSendBroadcastNotification(
                          title: _notifTitleCtrl.text,
                          body: _notifBodyCtrl.text,
                        );
                    _notifTitleCtrl.clear();
                    _notifBodyCtrl.clear();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Broadcast sent to all users!'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  },
                  icon: const Icon(LucideIcons.bellRing, size: 16),
                  label: const Text('SEND BROADCAST'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
