import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/npt_time.dart';
import '../../models/tournament.dart';
import '../../providers/app_providers.dart';

class AdminTournamentsScreen extends ConsumerWidget {
  const AdminTournamentsScreen({super.key});

  void _openCreateDialog(BuildContext context, WidgetRef ref) {
    final titleCtrl = TextEditingController();
    final prizeCtrl = TextEditingController(text: '10000');
    final feeCtrl = TextEditingController(text: '100');
    final maxCtrl = TextEditingController(text: '48');
    GameMode mode = GameMode.freeFire;
    SubMode subMode = SubMode.squad;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Create Official Tournament'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Tournament Name'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<GameMode>(
                  value: mode,
                  decoration: const InputDecoration(labelText: 'Game Mode'),
                  items: GameMode.values
                      .map((m) => DropdownMenuItem(value: m, child: Text(m.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setS(() => mode = v);
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<SubMode>(
                  value: subMode,
                  decoration: const InputDecoration(labelText: 'Sub-mode'),
                  items: SubMode.values
                      .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setS(() => subMode = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: prizeCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Prize Pool (NPR)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: feeCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Entry Fee (NPR)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: maxCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Max Slots'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty) return;
                final now = DateTime.now();
                final t = Tournament(
                  id: 't_${const Uuid().v4().substring(0, 6)}',
                  title: titleCtrl.text.trim(),
                  mode: mode,
                  subMode: subMode,
                  matchFormat: '${mode.label} ${subMode.label}',
                  description: 'Official Tournament Nepal event.',
                  rules: '1. Mobile devices only.\n2. No hacks or teaming.',
                  startTime: now.add(const Duration(days: 1)),
                  registrationCloseTime: now.add(const Duration(hours: 23)),
                  prizePool: double.tryParse(prizeCtrl.text) ?? 5000,
                  entryFee: double.tryParse(feeCtrl.text) ?? 50,
                  maxParticipants: int.tryParse(maxCtrl.text) ?? 48,
                  teamSize: subMode.defaultTeamSize,
                  status: TournamentStatus.upcoming,
                  organizerId: ref.read(currentUserProvider).valueOrNull?.uid ?? 'admin',
                  organizerName: 'Tournament Nepal Official',
                  createdAt: now,
                );
                await ref.read(appRepositoryProvider).adminSaveTournament(t);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  void _openRoomDialog(BuildContext context, WidgetRef ref, Tournament t) {
    final idCtrl = TextEditingController(text: t.roomId ?? '');
    final passCtrl = TextEditingController(text: t.roomPassword ?? '');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Release Room: ${t.title}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: idCtrl,
              decoration: const InputDecoration(labelText: 'Room ID'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: passCtrl,
              decoration: const InputDecoration(labelText: 'Room Password'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final res = await ref.read(appRepositoryProvider).adminReleaseRoom(
                    tournamentId: t.id,
                    roomId: idCtrl.text,
                    roomPassword: passCtrl.text,
                  );
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(res.message)),
                );
              }
            },
            child: const Text('Release to Players'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournaments = ref.watch(tournamentsProvider).valueOrNull ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Tournaments')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.neonRed,
        onPressed: () => _openCreateDialog(context, ref),
        icon: const Icon(LucideIcons.plus),
        label: const Text('New Tournament'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: tournaments.length,
        itemBuilder: (_, i) {
          final t = tournaments[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(
                    '${t.mode.label} • ${t.subMode.label} | ${t.joinedCount}/${t.maxParticipants} | ${CurrencyFormatter.formatNpr(t.prizePool)}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  Text(
                    'Start: ${NptTime.formatShortDateTime(t.startTime)} | Room: ${t.roomReleased ? t.roomId : "Not released"}',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _openRoomDialog(context, ref, t),
                        icon: const Icon(LucideIcons.key, size: 15),
                        label: const Text('Room ID/Pass'),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(LucideIcons.trash2, color: AppColors.error, size: 19),
                        onPressed: () async {
                          final res = await ref
                              .read(appRepositoryProvider)
                              .adminDeleteTournament(t.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(res.message)),
                            );
                          }
                        },
                      ),
                    ],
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
