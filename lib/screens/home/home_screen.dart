import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/match_model.dart';
import '../../models/tournament.dart';
import '../../providers/app_providers.dart';
import '../../widgets/tn_logo.dart';
import '../../widgets/tournament_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _carouselIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final wallet = ref.watch(walletBalanceProvider).valueOrNull;
    final unreadCount = ref.watch(unreadNotificationCountProvider);
    final tournaments = ref.watch(approvedTournamentsProvider);
    final matches = ref.watch(matchesProvider).valueOrNull ?? [];
    final winners = ref.watch(recentWinnersProvider).valueOrNull ?? [];
    final announcements = ref.watch(announcementsProvider).valueOrNull ?? [];

    final featuredAndUpcoming = tournaments
        .where((t) =>
            t.status == TournamentStatus.liveSoon ||
            t.status == TournamentStatus.upcoming ||
            t.status == TournamentStatus.ongoing)
        .toList();

    final liveMatches = matches
        .where((m) => m.state == MatchState.live || m.state == MatchState.upcoming)
        .toList();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.gold,
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 400));
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              // 1. Top Header (Avatar, Username/TN ID, Logo, Bell, Wallet Pill)
              Row(
                children: [
                  GestureDetector(
                    onTap: () => context.go('/profile'),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.goldGradient,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.royalPurple.withOpacity(0.5),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: AppColors.surfaceElevated,
                        child: Text(
                          (user?.username.isNotEmpty == true)
                              ? user!.username[0].toUpperCase()
                              : 'G',
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                user?.username ?? 'Guest Player',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            if (user?.isAdmin == true) ...[
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: () => context.push('/admin'),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.neonRed,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'ADMIN',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(LucideIcons.crown,
                                size: 12, color: AppColors.gold),
                            const SizedBox(width: 4),
                            Text(
                              'ID: ${user?.tnId ?? "GUEST"}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Notification Bell
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        onPressed: () => context.push('/notifications'),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.surfaceElevated,
                          side: const BorderSide(color: AppColors.border),
                        ),
                        icon: const Icon(LucideIcons.bell, size: 19),
                      ),
                      if (unreadCount > 0)
                        Positioned(
                          right: 4,
                          top: 4,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.neonRed,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '$unreadCount',
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  // Wallet Pill
                  InkWell(
                    onTap: () => context.push('/wallet/deposit'),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                            color: AppColors.gold.withOpacity(0.55)),
                      ),
                      child: Row(
                        children: [
                          const Icon(LucideIcons.wallet,
                              size: 16, color: AppColors.gold),
                          const SizedBox(width: 6),
                          Text(
                            CurrencyFormatter.formatNpr(wallet?.available ?? 0),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: AppColors.gold,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(LucideIcons.plus,
                                size: 12, color: Colors.black),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Brand Strip + Search Shortcut
              Row(
                children: [
                  const TnLogo(size: 32),
                  const Spacer(),
                  OutlinedButton.icon(
                    onPressed: () => context.push('/tournaments'),
                    icon: const Icon(LucideIcons.search, size: 15),
                    label: const Text('Search'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      textStyle: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                ],
              ),

              // Email Verification Notice
              if (user != null && !user.emailVerified) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.warning.withOpacity(0.5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(LucideIcons.alertTriangle,
                          color: AppColors.warning, size: 18),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Please verify your email to unlock all features.',
                          style: TextStyle(fontSize: 12.5),
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          final repo = ref.read(appRepositoryProvider);
                          if (AppConfig.isDemoMode) {
                            await repo.verifyEmailDemoOnly();
                          } else {
                            await repo.sendEmailVerification();
                          }
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(AppConfig.isDemoMode
                                    ? 'Email verified in demo mode!'
                                    : 'Verification email sent!'),
                              ),
                            );
                          }
                        },
                        child: Text(AppConfig.isDemoMode ? 'Verify Now' : 'Resend'),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 14),

              // 2. Promotional Banner Carousel
              CarouselSlider(
                options: CarouselOptions(
                  height: 154,
                  viewportFraction: 1.0,
                  autoPlay: true,
                  autoPlayInterval: const Duration(seconds: 5),
                  onPageChanged: (idx, _) =>
                      setState(() => _carouselIndex = idx),
                ),
                items: [
                  _PromoBanner(
                    tag: 'SEASON 4 • NEPAL',
                    title: 'FREE FIRE\nTOURNAMENT',
                    subtitle: 'PLAY • COMPETE • WIN',
                    prize: 'Rs. 50,000 Prize Pool',
                    colors: const [Color(0xFF3E1164), Color(0xFF151828)],
                    onTap: () => context.push('/tournament/t_nepal_cup'),
                  ),
                  _PromoBanner(
                    tag: 'HOST & EARN',
                    title: 'CREATE YOUR\nOWN CONTEST',
                    subtitle: 'LONE WOLF • CLASH SQUAD',
                    prize: '1v1, 2v2 & 4v4 Formats',
                    colors: const [Color(0xFF5A0E22), Color(0xFF141827)],
                    onTap: () => context.go('/create'),
                  ),
                  _PromoBanner(
                    tag: 'INSTANT LEDGER',
                    title: 'ESEWA & KHALTI\nWALLET',
                    subtitle: 'SAFE NPR DEPOSITS & PRIZES',
                    prize: 'Verified Payouts',
                    colors: const [Color(0xFF12352C), Color(0xFF141827)],
                    onTap: () => context.go('/wallet'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Center(
                child: AnimatedSmoothIndicator(
                  activeIndex: _carouselIndex,
                  count: 3,
                  effect: const ExpandingDotsEffect(
                    dotHeight: 6,
                    dotWidth: 6,
                    activeDotColor: AppColors.gold,
                    dotColor: AppColors.surfaceHighlight,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 3. Game Modes
              _SectionHeader(
                title: 'Game Modes',
                accentColor: AppColors.gold,
                onViewAll: () => context.push('/modes'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _ModeCard(
                      title: 'BR-Ranked',
                      subtitle: 'Solo / Duo / Squad',
                      icon: LucideIcons.crosshair,
                      gradient: const [Color(0xFF3F1669), Color(0xFF171A2B)],
                      borderColor: AppColors.royalPurple,
                      onTap: () =>
                          context.push('/tournaments?mode=${GameMode.freeFire.name}'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ModeCard(
                      title: 'Lone Wolf',
                      subtitle: '1v1 / 2v2',
                      icon: LucideIcons.swords,
                      gradient: const [Color(0xFF54101D), Color(0xFF171A2B)],
                      borderColor: AppColors.neonRed,
                      onTap: () =>
                          context.push('/tournaments?mode=${GameMode.loneWolf.name}'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ModeCard(
                      title: 'Clash Squad',
                      subtitle: '4v4',
                      icon: LucideIcons.shield,
                      gradient: const [Color(0xFF4F320D), Color(0xFF171A2B)],
                      borderColor: AppColors.gold,
                      onTap: () =>
                          context.push('/tournaments?mode=${GameMode.clashSquad.name}'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // 4. Featured & Upcoming Tournaments
              _SectionHeader(
                title: 'Featured & Upcoming',
                accentColor: AppColors.gold,
                onViewAll: () => context.push('/tournaments'),
              ),
              const SizedBox(height: 10),
              if (featuredAndUpcoming.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('No upcoming tournaments right now.'),
                  ),
                )
              else
                ...featuredAndUpcoming.take(3).map(
                      (t) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: TournamentCard(
                          tournament: t,
                          isFavorite:
                              user?.favoriteTournamentIds.contains(t.id) ?? false,
                          onFavoriteTap: () => ref
                              .read(appRepositoryProvider)
                              .toggleFavoriteTournament(t.id),
                          onTap: () => context.push('/tournament/${t.id}'),
                        ),
                      ),
                    ),

              const SizedBox(height: 14),

              // 5. Live Matches
              _SectionHeader(
                title: 'Live Matches',
                accentColor: AppColors.neonRed,
                isLiveDot: true,
                onViewAll: () => context.push('/live-matches'),
              ),
              const SizedBox(height: 10),
              if (liveMatches.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No live matches at the moment.'),
                  ),
                )
              else
                ...liveMatches.take(2).map(
                      (m) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () => context.push('/live-matches'),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    m.teamA,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                                Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: m.state == MatchState.live
                                            ? AppColors.neonRed
                                            : AppColors.surfaceHighlight,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        m.state.label,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${m.scoreA}  -  ${m.scoreB}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                                Expanded(
                                  child: Text(
                                    m.teamB,
                                    textAlign: TextAlign.end,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                ElevatedButton(
                                  onPressed: () => context.push('/live-matches'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.surfaceElevated,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    side: const BorderSide(
                                        color: AppColors.border),
                                  ),
                                  child: const Text(
                                    'Watch',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

              const SizedBox(height: 16),

              // 6. Recent Winners
              _SectionHeader(
                title: 'Recent Winners',
                accentColor: AppColors.gold,
                onViewAll: () => context.push('/live-matches'),
              ),
              const SizedBox(height: 10),
              Row(
                children: winners.take(3).map((w) {
                  final rankColor = w.rank == 1
                      ? AppColors.gold
                      : w.rank == 2
                          ? const Color(0xFFC0C0C0)
                          : const Color(0xFFCD7F32);
                  return Expanded(
                    child: Container(
                      margin: EdgeInsets.only(right: w.rank < 3 ? 8 : 0),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: rankColor.withOpacity(0.5)),
                      ),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: rankColor.withOpacity(0.2),
                            child: Text(
                              '#${w.rank}',
                              style: TextStyle(
                                color: rankColor,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            w.playerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            CurrencyFormatter.formatNpr(w.prizeWon),
                            style: TextStyle(
                              color: rankColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              // 7. Latest Announcements
              _SectionHeader(
                title: 'Latest Announcements',
                accentColor: AppColors.info,
                onViewAll: () => context.push('/notifications'),
              ),
              const SizedBox(height: 10),
              ...announcements.take(2).map(
                    (a) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            LucideIcons.megaphone,
                            size: 18,
                            color: a.isPinned ? AppColors.gold : AppColors.info,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  a.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  a.message,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Color accentColor;
  final bool isLiveDot;
  final VoidCallback onViewAll;

  const _SectionHeader({
    required this.title,
    required this.accentColor,
    this.isLiveDot = false,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: isLiveDot ? 10 : 4,
              height: isLiveDot ? 10 : 18,
              decoration: BoxDecoration(
                color: accentColor,
                shape: isLiveDot ? BoxShape.circle : BoxShape.rectangle,
                borderRadius: isLiveDot ? null : BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
        InkWell(
          onTap: onViewAll,
          child: const Row(
            children: [
              Text(
                'View All',
                style: TextStyle(
                  color: AppColors.gold,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 4),
              Icon(LucideIcons.arrowRight, size: 14, color: AppColors.gold),
            ],
          ),
        ),
      ],
    );
  }
}

class _PromoBanner extends StatelessWidget {
  final String tag;
  final String title;
  final String subtitle;
  final String prize;
  final List<Color> colors;
  final VoidCallback onTap;

  const _PromoBanner({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.prize,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: AppColors.gold.withOpacity(0.35)),
        ),
        child: Stack(
          children: [
            Positioned(
              right: 0,
              bottom: -10,
              child: Icon(
                LucideIcons.flame,
                size: 105,
                color: AppColors.gold.withOpacity(0.12),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.neonRed,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    tag,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        height: 1.08,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        subtitle,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      prize,
                      style: const TextStyle(
                        color: AppColors.goldLight,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final Color borderColor;
  final VoidCallback onTap;

  const _ModeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          border: Border.all(color: borderColor.withOpacity(0.55)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 28, color: borderColor),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
