import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/npt_time.dart';
import '../../models/registration.dart';
import '../../models/tournament.dart';
import '../../providers/app_providers.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/tournament_card.dart';

class MyContestsScreen extends ConsumerWidget {
  const MyContestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final allTournaments = ref.watch(tournamentsProvider).valueOrNull ?? [];
    final regs = ref.watch(userRegistrationsProvider).valueOrNull ?? [];

    final joinedIds = regs
        .where((r) => r.status != RegistrationStatus.cancelled)
        .map((r) => r.tournamentId)
        .toSet();
    final joinedTournaments =
        allTournaments.where((t) => joinedIds.contains(t.id)).toList();
    final createdContests = allTournaments
        .where((t) => user != null && t.organizerId == user.uid && t.isUserContest)
        .toList();

    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Contests'),
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: AppColors.gold,
            labelColor: AppColors.gold,
            unselectedLabelColor: AppColors.textSecondary,
            tabs: [
              Tab(text: 'Joined'),
              Tab(text: 'Created'),
              Tab(text: 'Upcoming'),
              Tab(text: 'Ongoing'),
              Tab(text: 'Completed'),
              Tab(text: 'Cancelled'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _JoinedTab(tournaments: joinedTournaments, regs: regs),
            _CreatedTab(contests: createdContests),
            _StatusTab(
              tournaments: joinedTournaments
                  .where((t) =>
                      t.status == TournamentStatus.upcoming ||
                      t.status == TournamentStatus.liveSoon)
                  .toList(),
              emptyTitle: 'No Upcoming Matches',
              emptySubtitle: 'Explore open tournaments and reserve your slot!',
            ),
            _StatusTab(
              tournaments: joinedTournaments
                  .where((t) => t.status == TournamentStatus.ongoing)
                  .toList(),
              emptyTitle: 'No Ongoing Matches',
              emptySubtitle: 'Live matches you joined will appear here.',
            ),
            _StatusTab(
              tournaments: joinedTournaments
                  .where((t) => t.status == TournamentStatus.completed)
                  .toList(),
              emptyTitle: 'No Completed Matches',
              emptySubtitle: 'Finished tournaments and results appear here.',
            ),
            _CancelledTab(regs: regs.where((r) => r.status == RegistrationStatus.cancelled).toList()),
          ],
        ),
      ),
    );
  }
}

class _JoinedTab extends StatelessWidget {
  final List<Tournament> tournaments;
  final List<Registration> regs;

  const _JoinedTab({required this.tournaments, required this.regs});

  @override
  Widget build(BuildContext context) {
    if (tournaments.isEmpty) {
      return EmptyStateView(
        icon: LucideIcons.trophy,
        title: 'No Joined Contests',
        subtitle: 'Enter a Free Fire, Lone Wolf, or Clash Squad tournament to compete.',
        actionLabel: 'Browse Tournaments',
        onAction: () => context.push('/tournaments'),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tournaments.length,
      itemBuilder: (_, i) {
        final t = tournaments[i];
        final reg = regs.where((r) => r.tournamentId == t.id).firstOrNull;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            children: [
              TournamentCard(
                tournament: t,
                onTap: () => context.push('/tournament/${t.id}'),
              ),
              if (reg != null)
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Status: ${reg.status.label}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        t.roomReleased && t.roomId != null
                            ? 'Room: ${t.roomId} | Pass: ${t.roomPassword}'
                            : 'Room ID not released yet',
                        style: TextStyle(
                          fontSize: 12,
                          color: t.roomReleased ? AppColors.success : AppColors.textMuted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CreatedTab extends StatelessWidget {
  final List<Tournament> contests;

  const _CreatedTab({required this.contests});

  @override
  Widget build(BuildContext context) {
    if (contests.isEmpty) {
      return EmptyStateView(
        icon: LucideIcons.plusCircle,
        title: 'No Created Contests',
        subtitle: 'Host your own Lone Wolf or Clash Squad contest!',
        actionLabel: 'Create Contest',
        onAction: () => context.go('/create'),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: contests.length,
      itemBuilder: (_, i) {
        final c = contests[i];
        final approvalColor = c.approvalStatus == ApprovalStatus.approved
            ? AppColors.success
            : c.approvalStatus == ApprovalStatus.rejected
                ? AppColors.error
                : AppColors.warning;
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(14),
            title: Text(c.title, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('${c.mode.label} • ${c.subMode.label} • ${NptTime.formatShortDateTime(c.startTime)}'),
                const SizedBox(height: 4),
                Text(
                  'Approval: ${c.approvalStatus.code} • ${c.joinedCount}/${c.maxParticipants} joined',
                  style: TextStyle(color: approvalColor, fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ],
            ),
            trailing: const Icon(LucideIcons.settings2, color: AppColors.gold),
            onTap: () => context.push('/contest-manage/${c.id}'),
          ),
        );
      },
    );
  }
}

class _StatusTab extends StatelessWidget {
  final List<Tournament> tournaments;
  final String emptyTitle;
  final String emptySubtitle;

  const _StatusTab({
    required this.tournaments,
    required this.emptyTitle,
    required this.emptySubtitle,
  });

  @override
  Widget build(BuildContext context) {
    if (tournaments.isEmpty) {
      return EmptyStateView(title: emptyTitle, subtitle: emptySubtitle);
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tournaments.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TournamentCard(
          tournament: tournaments[i],
          onTap: () => context.push('/tournament/${tournaments[i].id}'),
        ),
      ),
    );
  }
}

class _CancelledTab extends StatelessWidget {
  final List<Registration> regs;

  const _CancelledTab({required this.regs});

  @override
  Widget build(BuildContext context) {
    if (regs.isEmpty) {
      return const EmptyStateView(
        title: 'No Cancelled Contests',
        subtitle: 'Cancelled registrations will appear here.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: regs.length,
      itemBuilder: (_, i) {
        final r = regs[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            title: Text(r.tournamentTitle),
            subtitle: Text('Entry: ${CurrencyFormatter.formatNpr(r.amountPaid)} • ${r.status.label}'),
          ),
        );
      },
    );
  }
}
