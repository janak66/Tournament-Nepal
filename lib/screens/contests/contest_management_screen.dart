import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/npt_time.dart';
import '../../models/tournament.dart';
import '../../providers/app_providers.dart';
import '../../widgets/empty_state_view.dart';

class ContestManagementScreen extends ConsumerWidget {
  final String tournamentId;

  const ContestManagementScreen({super.key, required this.tournamentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournaments = ref.watch(tournamentsProvider).valueOrNull ?? [];
    final contest = tournaments.where((t) => t.id == tournamentId).firstOrNull;
    final regs = ref.watch(tournamentRegistrationsProvider(tournamentId)).valueOrNull ?? [];

    if (contest == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Manage Contest')),
        body: const Center(child: Text('Contest not found.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Contest Management')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(contest.title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Text('Approval Status: ${contest.approvalStatus.code}',
                      style: TextStyle(
                        color: contest.approvalStatus == ApprovalStatus.approved
                            ? AppColors.success
                            : AppColors.warning,
                        fontWeight: FontWeight.w700,
                      )),
                  Text('Start: ${NptTime.formatDateTime(contest.startTime)}'),
                  Text(
                    'Participants: ${contest.joinedCount}/${contest.maxParticipants} | Prize: ${CurrencyFormatter.formatNpr(contest.prizePool)}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Registered Participants (${regs.length})',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          if (regs.isEmpty)
            const EmptyStateView(
              icon: LucideIcons.users,
              title: 'No Participants Yet',
              subtitle: 'Once approved, players who register will appear here.',
            )
          else
            ...regs.map(
              (r) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.surfaceElevated,
                    child: Icon(LucideIcons.user, color: AppColors.gold),
                  ),
                  title: Text(r.teamName ?? r.playerName,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    'UID: ${r.freeFireUid} • Status: ${r.status.label}'
                    '${r.teammateUids.isNotEmpty ? "\nSquad UIDs: ${r.teammateUids.join(", ")}" : ""}',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
