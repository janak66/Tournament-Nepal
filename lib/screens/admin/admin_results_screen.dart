import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../models/match_model.dart';
import '../../providers/app_providers.dart';

class AdminResultsScreen extends ConsumerWidget {
  const AdminResultsScreen({super.key});

  void _openEditMatch(BuildContext context, WidgetRef ref, MatchModel m) {
    final scoreACtrl = TextEditingController(text: '${m.scoreA}');
    final scoreBCtrl = TextEditingController(text: '${m.scoreB}');
    final winnerCtrl = TextEditingController(text: m.winnerName ?? '');
    MatchState state = m.state;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text('Update ${m.teamA} vs ${m.teamB}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<MatchState>(
                value: state,
                decoration: const InputDecoration(labelText: 'Match State'),
                items: MatchState.values
                    .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setS(() => state = v);
                },
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: scoreACtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: m.teamA),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: scoreBCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: m.teamB),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: winnerCtrl,
                decoration: const InputDecoration(labelText: 'Winner Name (Optional)'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final updated = m.copyWith(
                  scoreA: int.tryParse(scoreACtrl.text) ?? m.scoreA,
                  scoreB: int.tryParse(scoreBCtrl.text) ?? m.scoreB,
                  state: state,
                  winnerName: winnerCtrl.text.trim().isEmpty ? null : winnerCtrl.text.trim(),
                );
                await ref.read(appRepositoryProvider).adminUpdateMatchResult(updated);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = ref.watch(matchesProvider).valueOrNull ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Result & Prize Management')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: matches.length,
        itemBuilder: (_, i) {
          final m = matches[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${m.tournamentTitle} • ${m.roundName}',
                      style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text('${m.teamA} (${m.scoreA}) vs ${m.teamB} (${m.scoreB}) • ${m.state.label}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _openEditMatch(context, ref, m),
                        icon: const Icon(LucideIcons.edit3, size: 16),
                        label: const Text('Update Score'),
                      ),
                      const SizedBox(width: 10),
                      if (m.standings.any((s) => !s.prizeDistributed))
                        ElevatedButton.icon(
                          onPressed: () async {
                            final res = await ref
                                .read(appRepositoryProvider)
                                .adminDistributePrizes(m.id);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(res.message)),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                          icon: const Icon(LucideIcons.award, size: 16),
                          label: const Text('Distribute Prizes'),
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
