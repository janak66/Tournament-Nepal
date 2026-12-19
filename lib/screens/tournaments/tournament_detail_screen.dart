import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/npt_time.dart';
import '../../models/registration.dart';
import '../../models/tournament.dart';
import '../../providers/app_providers.dart';
import '../../widgets/tournament_card.dart';

class TournamentDetailScreen extends ConsumerWidget {
  final String tournamentId;

  const TournamentDetailScreen({super.key, required this.tournamentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final tournaments = ref.watch(tournamentsProvider).valueOrNull ?? [];
    final regs = ref.watch(userRegistrationsProvider).valueOrNull ?? [];

    final tournament = tournaments.where((t) => t.id == tournamentId).firstOrNull;
    if (tournament == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tournament')),
        body: const Center(child: Text('Tournament not found.')),
      );
    }

    final myReg = regs.where((r) =>
        r.tournamentId == tournament.id &&
        r.status != RegistrationStatus.cancelled &&
        r.status != RegistrationStatus.rejected).firstOrNull;
    final isRegistered = myReg != null;
    final isFavorite = user?.favoriteTournamentIds.contains(tournament.id) ?? false;

    void handleEnter() {
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please login to enter tournaments.')),
        );
        context.push('/login');
        return;
      }
      if (!tournament.isRegistrationOpen) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration is currently closed or full.')),
        );
        return;
      }
      if (isRegistered) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You are already registered for this tournament.')),
        );
        return;
      }
      context.push('/tournament/${tournament.id}/register');
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tournament Details'),
        actions: [
          IconButton(
            onPressed: () => ref
                .read(appRepositoryProvider)
                .toggleFavoriteTournament(tournament.id),
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? AppColors.neonRed : null,
            ),
          ),
          IconButton(
            onPressed: () {
              Share.share(
                'Join "${tournament.title}" on Tournament Nepal! Prize Pool: ${CurrencyFormatter.formatNpr(tournament.prizePool)} | Starts ${NptTime.formatDateTime(tournament.startTime)}',
              );
            },
            icon: const Icon(LucideIcons.share2),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Entry Fee',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                  ),
                  Text(
                    tournament.entryFee == 0
                        ? 'FREE'
                        : CurrencyFormatter.formatNpr(tournament.entryFee),
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: isRegistered || !tournament.isRegistrationOpen
                      ? null
                      : handleEnter,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isRegistered ? AppColors.success : AppColors.neonRed,
                    disabledBackgroundColor: isRegistered
                        ? AppColors.success.withOpacity(0.25)
                        : AppColors.surfaceHighlight,
                  ),
                  child: Text(
                    isRegistered
                        ? 'REGISTERED (${myReg.status.label.toUpperCase()})'
                        : tournament.isFull
                            ? 'SLOTS FULL'
                            : tournament.isRegistrationOpen
                                ? 'ENTER TOURNAMENT'
                                : 'REGISTRATION CLOSED',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Banner header
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.heroBannerGradient,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusBadge(
                      label: tournament.status.label,
                      color: AppColors.neonRed,
                      pulse: tournament.status == TournamentStatus.ongoing ||
                          tournament.status == TournamentStatus.liveSoon,
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(
                      label: '${tournament.mode.label} • ${tournament.subMode.label}',
                      color: AppColors.gold,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  tournament.title,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'Organized by ${tournament.organizerName}',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _HeaderStat(
                      label: 'Prize Pool',
                      value: CurrencyFormatter.formatNpr(tournament.prizePool),
                      color: AppColors.gold,
                    ),
                    _HeaderStat(
                      label: 'Slots',
                      value: '${tournament.joinedCount}/${tournament.maxParticipants}',
                      color: AppColors.textPrimary,
                    ),
                    _HeaderStat(
                      label: 'Available',
                      value: '${tournament.availableSlots}',
                      color: AppColors.success,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Room ID & Password Box (only visible to eligible registered users or admin)
          if (isRegistered || user?.isAdmin == true)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: tournament.roomReleased
                      ? AppColors.success.withOpacity(0.6)
                      : AppColors.border,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        tournament.roomReleased
                            ? LucideIcons.unlock
                            : LucideIcons.lock,
                        size: 18,
                        color: tournament.roomReleased
                            ? AppColors.success
                            : AppColors.gold,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Custom Room Credentials',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (tournament.roomReleased && tournament.roomId != null) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Room ID: ${tournament.roomId}\nPassword: ${tournament.roomPassword ?? "-"}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.goldLight,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(
                                text:
                                    'ID: ${tournament.roomId} | Pass: ${tournament.roomPassword}',
                              ),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Room credentials copied!')),
                            );
                          },
                          icon: const Icon(LucideIcons.copy, size: 18),
                        ),
                      ],
                    ),
                  ] else
                    const Text(
                      'Room ID & Password will appear here 15 minutes before match start once released by the administrator.',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                    ),
                ],
              ),
            ),

          // Schedule & Format Details
          _DetailCard(
            title: 'Match Schedule & Format',
            children: [
              _InfoRow('Date', NptTime.formatDate(tournament.startTime)),
              _InfoRow('Starting Time', NptTime.formatTime(tournament.startTime)),
              _InfoRow(
                'Registration Closes',
                NptTime.formatDateTime(tournament.registrationCloseTime),
              ),
              _InfoRow('Match Format', tournament.matchFormat),
              _InfoRow('Max Participants', '${tournament.maxParticipants} (${tournament.teamSize} per entry)'),
              _InfoRow('Countdown', NptTime.timeUntil(tournament.startTime)),
            ],
          ),

          const SizedBox(height: 14),

          // Description
          _DetailCard(
            title: 'Description',
            children: [
              Text(
                tournament.description,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.45),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Prize Distribution
          if (tournament.prizeDistribution.isNotEmpty) ...[
            _DetailCard(
              title: 'Prize Distribution',
              children: tournament.prizeDistribution
                  .map(
                    (p) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(p.rank, style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text(
                            CurrencyFormatter.formatNpr(p.amount),
                            style: const TextStyle(
                              color: AppColors.gold,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 14),
          ],

          // Rules
          _DetailCard(
            title: 'Rules & Regulations',
            children: [
              Text(
                tournament.rules,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _HeaderStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
          Text(
            value,
            style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _DetailCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 135,
            child: Text(label, style: const TextStyle(color: AppColors.textMuted)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
