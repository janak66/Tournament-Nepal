import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../models/tournament.dart';
import '../../providers/app_providers.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/tournament_card.dart';

enum SortOption { startTime, prizePoolDesc, entryFeeAsc }

class TournamentListScreen extends ConsumerStatefulWidget {
  final String? initialMode;
  final String? initialSubMode;

  const TournamentListScreen({
    super.key,
    this.initialMode,
    this.initialSubMode,
  });

  @override
  ConsumerState<TournamentListScreen> createState() =>
      _TournamentListScreenState();
}

class _TournamentListScreenState extends ConsumerState<TournamentListScreen> {
  GameMode? _selectedMode;
  SubMode? _selectedSubMode;
  String _statusFilter = 'All'; // All, Upcoming, Ongoing, Completed
  String _feeFilter = 'All'; // All, Free, <= 50, <= 100
  SortOption _sort = SortOption.startTime;
  String _search = '';

  @override
  void initState() {
    super.initState();
    if (widget.initialMode != null) {
      _selectedMode = GameMode.values
          .where((e) => e.name == widget.initialMode)
          .firstOrNull;
    }
    if (widget.initialSubMode != null) {
      _selectedSubMode = SubMode.values
          .where((e) => e.name == widget.initialSubMode)
          .firstOrNull;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final all = ref.watch(approvedTournamentsProvider);

    final filtered = all.where((t) {
      if (_selectedMode != null && t.mode != _selectedMode) return false;
      if (_selectedSubMode != null && t.subMode != _selectedSubMode) return false;
      if (_search.trim().isNotEmpty) {
        final q = _search.trim().toLowerCase();
        if (!t.title.toLowerCase().contains(q) &&
            !t.organizerName.toLowerCase().contains(q)) {
          return false;
        }
      }
      if (_statusFilter == 'Upcoming' &&
          t.status != TournamentStatus.upcoming &&
          t.status != TournamentStatus.liveSoon) {
        return false;
      }
      if (_statusFilter == 'Ongoing' && t.status != TournamentStatus.ongoing) {
        return false;
      }
      if (_statusFilter == 'Completed' && t.status != TournamentStatus.completed) {
        return false;
      }
      if (_feeFilter == 'Free' && t.entryFee > 0) return false;
      if (_feeFilter == '<= Rs. 50' && t.entryFee > 50) return false;
      if (_feeFilter == '<= Rs. 100' && t.entryFee > 100) return false;
      return true;
    }).toList();

    filtered.sort((a, b) {
      switch (_sort) {
        case SortOption.startTime:
          return a.startTime.compareTo(b.startTime);
        case SortOption.prizePoolDesc:
          return b.prizePool.compareTo(a.prizePool);
        case SortOption.entryFeeAsc:
          return a.entryFee.compareTo(b.entryFee);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedMode?.label ?? 'All Tournaments'),
        actions: [
          PopupMenuButton<SortOption>(
            icon: const Icon(LucideIcons.arrowUpDown, size: 20),
            onSelected: (v) => setState(() => _sort = v),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: SortOption.startTime,
                child: Text('Sort: Starting Soonest'),
              ),
              PopupMenuItem(
                value: SortOption.prizePoolDesc,
                child: Text('Sort: Highest Prize Pool'),
              ),
              PopupMenuItem(
                value: SortOption.entryFeeAsc,
                child: Text('Sort: Lowest Entry Fee'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: const InputDecoration(
                hintText: 'Search tournaments or organizers...',
                prefixIcon: Icon(LucideIcons.search, size: 18),
              ),
            ),
          ),
          // Mode chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All Modes'),
                  selected: _selectedMode == null,
                  onSelected: (_) => setState(() {
                    _selectedMode = null;
                    _selectedSubMode = null;
                  }),
                ),
                const SizedBox(width: 8),
                ...GameMode.values.map((m) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(m.shortLabel),
                        selected: _selectedMode == m,
                        onSelected: (_) => setState(() {
                          _selectedMode = _selectedMode == m ? null : m;
                          _selectedSubMode = null;
                        }),
                      ),
                    )),
              ],
            ),
          ),
          // Status & Fee filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                for (final s in ['All', 'Upcoming', 'Ongoing', 'Completed'])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(s),
                      selected: _statusFilter == s,
                      onSelected: (_) => setState(() => _statusFilter = s),
                    ),
                  ),
                const SizedBox(width: 8),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _feeFilter,
                    dropdownColor: AppColors.surfaceElevated,
                    items: const [
                      DropdownMenuItem(value: 'All', child: Text('Fee: Any')),
                      DropdownMenuItem(value: 'Free', child: Text('Fee: Free')),
                      DropdownMenuItem(value: '<= Rs. 50', child: Text('Fee: ≤ Rs. 50')),
                      DropdownMenuItem(value: '<= Rs. 100', child: Text('Fee: ≤ Rs. 100')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _feeFilter = v);
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: filtered.isEmpty
                ? EmptyStateView(
                    icon: LucideIcons.trophy,
                    title: 'No Matching Tournaments',
                    subtitle: 'Try clearing your filters or create your own contest!',
                    actionLabel: 'Reset Filters',
                    onAction: () => setState(() {
                      _selectedMode = null;
                      _selectedSubMode = null;
                      _statusFilter = 'All';
                      _feeFilter = 'All';
                      _search = '';
                    }),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final t = filtered[i];
                      return Padding(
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
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
