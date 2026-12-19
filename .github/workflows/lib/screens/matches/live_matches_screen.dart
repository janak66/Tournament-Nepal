import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/npt_time.dart';
import '../../models/match_model.dart';
import '../../providers/app_providers.dart';
import '../../widgets/empty_state_view.dart';

class LiveMatchesScreen extends ConsumerWidget {
  const LiveMatchesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = ref.watch(matchesProvider).valueOrNull ?? [];
    final live = matches.where((m) => m.state == MatchState.live).toList();
    final upcoming = matches.where((m) => m.state == MatchState.upcoming).toList();
    final completed = matches.where((m) => m.state == MatchState.completed).toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Live Matches & Results'),
          bottom: const TabBar(
            indicatorColor: AppColors.neonRed,
            labelColor: AppColors.gold,
            tabs: [
              Tab(text: 'Live'),
              Tab(text: 'Upcoming'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _MatchList(matches: live, emptyMsg: 'No live matches right now.'),
            _MatchList(matches: upcoming, emptyMsg: 'No upcoming matches scheduled.'),
            _MatchList(matches: completed, emptyMsg: 'No completed match results yet.'),
          ],
        ),
      ),
    );
  }
}

class _MatchList extends StatelessWidget {
  final List<MatchModel> matches;
  final String emptyMsg;

  const _MatchList({required this.matches, required this.emptyMsg});

  @override
  Widget build(BuildContext context) {
    if (matches.isEmpty) {
      return EmptyStateView(
        icon: LucideIcons.tv,
        title: emptyMsg,
        subtitle: 'Check back soon for real-time match scores and standings.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: matches.length,
      itemBuilder: (_, i) {
        final m = matches[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${m.tournamentTitle} • ${m.roundName}',
                        style: const TextStyle(
                            color: AppColors.gold, fontWeight: FontWeight.w700, fontSize: 12.5),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: m.state == MatchState.live
                            ? AppColors.neonRed
                            : m.state == MatchState.completed
                                ? AppColors.success.withOpacity(0.2)
                                : AppColors.info.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        m.state.label,
                        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(m.teamA,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    ),
                    Text(
                      '${m.scoreA}  -  ${m.scoreB}',
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
                    ),
                    Expanded(
                      child: Text(m.teamB,
                          textAlign: TextAlign.end,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  NptTime.formatDateTime(m.scheduledAt),
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
                if (m.winnerName != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Winner: ${m.winnerName}',
                    style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700),
                  ),
                ],
                if (m.standings.isNotEmpty) ...[
                  const Divider(height: 20),
                  const Text('Standings & Prizes',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 6),
                  ...m.standings.map(
                    (s) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 30,
                            child: Text('#${s.rank}',
                                style: const TextStyle(
                                    color: AppColors.gold, fontWeight: FontWeight.w700)),
                          ),
                          Expanded(child: Text(s.participantName)),
                          Text('${s.kills}K • ${s.points}pts',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          const SizedBox(width: 10),
                          Text(
                            CurrencyFormatter.formatNpr(s.prizeWon),
                            style: TextStyle(
                              color: s.prizeDistributed ? AppColors.success : AppColors.warning,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
