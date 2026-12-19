import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/npt_time.dart';
import '../../models/tournament.dart';
import '../../providers/app_providers.dart';
import '../../widgets/empty_state_view.dart';

class AdminContestsScreen extends ConsumerWidget {
  const AdminContestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(tournamentsProvider).valueOrNull ?? [];
    final pending = all
        .where((t) => t.approvalStatus == ApprovalStatus.pendingApproval)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Contest Approvals')),
      body: pending.isEmpty
          ? const EmptyStateView(
              icon: LucideIcons.checkCircle2,
              title: 'No Pending Contests',
              subtitle: 'All user-created Lone Wolf and Clash Squad contests have been reviewed.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: pending.length,
              itemBuilder: (_, i) {
                final c = pending[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.title, style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          'By ${c.organizerName} • ${c.mode.label} (${c.subMode.label})',
                          style: const TextStyle(color: AppColors.gold, fontSize: 12.5),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Entry: ${CurrencyFormatter.formatNpr(c.entryFee)} | Prize: ${CurrencyFormatter.formatNpr(c.prizePool)} | Max: ${c.maxParticipants}',
                        ),
                        Text('Start: ${NptTime.formatDateTime(c.startTime)}'),
                        const SizedBox(height: 8),
                        Text(c.description, style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final res = await ref
                                      .read(appRepositoryProvider)
                                      .adminReviewContest(tournamentId: c.id, approve: false);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(res.message)),
                                    );
                                  }
                                },
                                icon: const Icon(LucideIcons.x, size: 16, color: AppColors.error),
                                label: const Text('Reject'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  final res = await ref
                                      .read(appRepositoryProvider)
                                      .adminReviewContest(tournamentId: c.id, approve: true);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(res.message)),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.success),
                                icon: const Icon(LucideIcons.check, size: 16),
                                label: const Text('Approve'),
                              ),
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
