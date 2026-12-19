import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../models/team.dart';
import '../../providers/app_providers.dart';
import '../../widgets/empty_state_view.dart';

class TeamManagementScreen extends ConsumerWidget {
  const TeamManagementScreen({super.key});

  void _openCreateDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final tagCtrl = TextEditingController();
    final uid1Ctrl = TextEditingController();
    final uid2Ctrl = TextEditingController();
    final uid3Ctrl = TextEditingController();
    final uid4Ctrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Create New Squad'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Team Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: tagCtrl,
                decoration: const InputDecoration(labelText: 'Tag (e.g. SHDW)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: uid1Ctrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Leader FF UID'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: uid2Ctrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Player 2 FF UID'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: uid3Ctrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Player 3 FF UID'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: uid4Ctrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Player 4 FF UID'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              final members = <TeamMember>[
                if (uid1Ctrl.text.trim().isNotEmpty)
                  TeamMember(name: 'Leader', freeFireUid: uid1Ctrl.text.trim(), role: 'Leader'),
                if (uid2Ctrl.text.trim().isNotEmpty)
                  TeamMember(name: 'Player 2', freeFireUid: uid2Ctrl.text.trim()),
                if (uid3Ctrl.text.trim().isNotEmpty)
                  TeamMember(name: 'Player 3', freeFireUid: uid3Ctrl.text.trim()),
                if (uid4Ctrl.text.trim().isNotEmpty)
                  TeamMember(name: 'Player 4', freeFireUid: uid4Ctrl.text.trim()),
              ];
              await ref.read(appRepositoryProvider).saveTeam(
                    name: nameCtrl.text,
                    tag: tagCtrl.text.isEmpty ? 'NP' : tagCtrl.text,
                    members: members,
                  );
              if (context.mounted) Navigator.of(context).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teams = ref.watch(userTeamsProvider).valueOrNull ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('My Teams')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.gold,
        foregroundColor: Colors.black,
        onPressed: () => _openCreateDialog(context, ref),
        icon: const Icon(LucideIcons.plus),
        label: const Text('New Team'),
      ),
      body: teams.isEmpty
          ? EmptyStateView(
              icon: LucideIcons.users,
              title: 'No Saved Teams',
              subtitle: 'Save your Duo or Squad UIDs for 1-tap tournament registration.',
              actionLabel: 'Create Squad',
              onAction: () => _openCreateDialog(context, ref),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: teams.length,
              itemBuilder: (_, i) {
                final tm = teams[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${tm.name} [${tm.tag}]',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                                color: AppColors.gold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(LucideIcons.trash2,
                                  size: 18, color: AppColors.error),
                              onPressed: () =>
                                  ref.read(appRepositoryProvider).deleteTeam(tm.id),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ...tm.members.map(
                          (m) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text('${m.name} (${m.role}) — UID: ${m.freeFireUid}'),
                          ),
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
