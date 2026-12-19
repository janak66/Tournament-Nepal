import 'dart:async';
import 'package:uuid/uuid.dart';

import '../models/admin_settings.dart';
import '../models/app_user.dart';
import '../models/match_model.dart';
import '../models/notification_models.dart';
import '../models/payment_models.dart';
import '../models/registration.dart';
import '../models/team.dart';
import '../models/tournament.dart';
import '../models/wallet_models.dart';
import 'app_repository.dart';

/// Reactive in-memory demo backend.
/// Clearly separated from production Firebase and enforces all business rules
/// (duplicate registration prevention, atomic slot checks, ledger integrity,
/// manual payment pending state, and role-based admin checks).
class DemoRepository implements AppRepository {
  final _uuid = const Uuid();

  AppUser? _currentUser;
  final Map<String, String> _passwords = {};
  final List<AppUser> _users = [];
  final List<Tournament> _tournaments = [];
  final List<Registration> _registrations = [];
  final List<Team> _teams = [];
  final List<MatchModel> _matches = [];
  final List<RecentWinner> _winners = [];
  final Map<String, WalletBalance> _balances = {};
  final List<WalletTransaction> _transactions = [];
  final List<PaymentRequest> _paymentRequests = [];
  final List<WithdrawalRequest> _withdrawals = [];
  final List<AppNotification> _notifications = [];
  final List<Announcement> _announcements = [];
  AdminSettings _settings = const AdminSettings();

  final _userCtrl = StreamController<AppUser?>.broadcast();
  final _allUsersCtrl = StreamController<List<AppUser>>.broadcast();
  final _tournamentsCtrl = StreamController<List<Tournament>>.broadcast();
  final _registrationsCtrl = StreamController<List<Registration>>.broadcast();
  final _teamsCtrl = StreamController<List<Team>>.broadcast();
  final _matchesCtrl = StreamController<List<MatchModel>>.broadcast();
  final _winnersCtrl = StreamController<List<RecentWinner>>.broadcast();
  final _walletCtrl = StreamController<Map<String, WalletBalance>>.broadcast();
  final _txCtrl = StreamController<List<WalletTransaction>>.broadcast();
  final _paymentsCtrl = StreamController<List<PaymentRequest>>.broadcast();
  final _withdrawalsCtrl = StreamController<List<WithdrawalRequest>>.broadcast();
  final _notificationsCtrl = StreamController<List<AppNotification>>.broadcast();
  final _announcementsCtrl = StreamController<List<Announcement>>.broadcast();
  final _settingsCtrl = StreamController<AdminSettings>.broadcast();

  DemoRepository() {
    _seedData();
  }

  void _seedData() {
    final now = DateTime.now();

    final player = AppUser(
      uid: 'user_shadow',
      tnId: 'TN12345',
      username: 'ShadowGaming',
      email: 'shadow@tournamentnepal.com',
      freeFireUid: '2847591023',
      phone: '9841234567',
      emailVerified: true,
      isAdmin: false,
      tournamentsJoined: 14,
      totalWins: 4,
      totalEarnings: 12500,
      createdContestsCount: 1,
      referralCode: 'SHADOW25',
      favoriteTournamentIds: ['t_nepal_cup'],
      createdAt: DateTime(2026, 1, 15),
    );

    final admin = AppUser(
      uid: 'user_admin',
      tnId: 'TN00001',
      username: 'NepalAdmin',
      email: 'admin@tournamentnepal.com',
      freeFireUid: '1000000001',
      phone: '9800000001',
      emailVerified: true,
      isAdmin: true,
      referralCode: 'ADMINNP',
      createdAt: DateTime(2025, 11, 1),
    );

    final player2 = AppUser(
      uid: 'user_ffking',
      tnId: 'TN88412',
      username: 'FF_King',
      email: 'ffking@example.com',
      freeFireUid: '3948102944',
      emailVerified: true,
      tournamentsJoined: 32,
      totalWins: 11,
      totalEarnings: 42000,
      referralCode: 'FFKING99',
      createdAt: DateTime(2026, 2, 2),
    );

    _users.addAll([player, admin, player2]);
    _passwords['shadow@tournamentnepal.com'] = 'Demo@123';
    _passwords['admin@tournamentnepal.com'] = 'Admin@123';
    _passwords['ffking@example.com'] = 'Demo@123';

    _balances[player.uid] = WalletBalance(userId: player.uid, available: 250, pending: 500, updatedAt: now);
    _balances[admin.uid] = WalletBalance(userId: admin.uid, available: 50000, pending: 0, updatedAt: now);
    _balances[player2.uid] = WalletBalance(userId: player2.uid, available: 1850, pending: 0, updatedAt: now);

    _tournaments.addAll([
      Tournament(
        id: 't_nepal_cup',
        title: 'Nepal Free Fire Cup',
        mode: GameMode.freeFire,
        subMode: SubMode.squad,
        matchFormat: 'Bermuda • 3 Maps Booyah Points',
        description:
            'Premier Nepal community Battle Royale Squad Championship. Compete against top Nepali squads for the Rs. 50,000 prize pool.',
        rules:
            '1. No emulators or third-party hacks.\n2. All players must join room 10 mins before start.\n3. Minimum level 40 Free Fire account required.\n4. Screenshot final scoreboard for dispute resolution.',
        startTime: now.add(const Duration(hours: 3, minutes: 30)),
        registrationCloseTime: now.add(const Duration(hours: 3)),
        prizePool: 50000,
        entryFee: 100,
        feePerTeam: true,
        maxParticipants: 1000,
        joinedCount: 992,
        teamSize: 4,
        status: TournamentStatus.liveSoon,
        isFeatured: true,
        organizerId: 'user_admin',
        organizerName: 'Tournament Nepal Official',
        prizeDistribution: const [
          PrizeTier(rank: '1st Place (Booyah)', amount: 25000),
          PrizeTier(rank: '2nd Place', amount: 15000),
          PrizeTier(rank: '3rd Place', amount: 10000),
        ],
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      Tournament(
        id: 't_br_solo',
        title: 'Kathmandu Solo Rush #18',
        mode: GameMode.freeFire,
        subMode: SubMode.solo,
        matchFormat: 'Purgatory • Single Match',
        description: 'Fast-paced solo survival match with per-kill bonus and Booyah prize.',
        rules: '1. Mobile devices only.\n2. Teaming in Solo leads to permanent ban.\n3. Room ID releases 15 mins before match.',
        startTime: now.add(const Duration(hours: 6)),
        registrationCloseTime: now.add(const Duration(hours: 5, minutes: 30)),
        prizePool: 5000,
        entryFee: 50,
        maxParticipants: 48,
        joinedCount: 34,
        teamSize: 1,
        status: TournamentStatus.upcoming,
        isFeatured: true,
        organizerId: 'user_admin',
        organizerName: 'Tournament Nepal Official',
        prizeDistribution: const [
          PrizeTier(rank: '1st Place', amount: 2500),
          PrizeTier(rank: '2nd Place', amount: 1500),
          PrizeTier(rank: '3rd Place', amount: 1000),
        ],
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      Tournament(
        id: 't_br_duo',
        title: 'Himalayan Duo Showdown',
        mode: GameMode.freeFire,
        subMode: SubMode.duo,
        matchFormat: 'Kalahari • 2 Maps',
        description: 'Grab your duo partner and dominate the Kalahari desert.',
        rules: '1. Both players must register valid Free Fire UIDs.\n2. No grenade spam in final zone.',
        startTime: now.add(const Duration(days: 1, hours: 2)),
        registrationCloseTime: now.add(const Duration(days: 1)),
        prizePool: 10000,
        entryFee: 80,
        feePerTeam: true,
        maxParticipants: 24,
        joinedCount: 16,
        teamSize: 2,
        status: TournamentStatus.upcoming,
        organizerId: 'user_admin',
        organizerName: 'Tournament Nepal Official',
        prizeDistribution: const [
          PrizeTier(rank: '1st Place', amount: 6000),
          PrizeTier(rank: '2nd Place', amount: 4000),
        ],
        createdAt: now.subtract(const Duration(hours: 20)),
      ),
      Tournament(
        id: 't_lw_1v1',
        title: 'Lone Wolf 1v1 Headshot King',
        mode: GameMode.loneWolf,
        subMode: SubMode.oneVsOne,
        matchFormat: 'Iron Cage • Best of 9 Rounds',
        description: 'Pure mechanical skill 1v1 Lone Wolf bracket. Desert Eagle & MP40 only.',
        rules: '1. No character skills.\n2. No rooftop camping.\n3. Winner advances to finals.',
        startTime: now.add(const Duration(hours: 2)),
        registrationCloseTime: now.add(const Duration(hours: 1, minutes: 30)),
        prizePool: 2000,
        entryFee: 30,
        maxParticipants: 16,
        joinedCount: 12,
        teamSize: 1,
        status: TournamentStatus.upcoming,
        isFeatured: true,
        organizerId: 'user_admin',
        organizerName: 'Tournament Nepal Official',
        prizeDistribution: const [
          PrizeTier(rank: 'Champion', amount: 1500),
          PrizeTier(rank: 'Runner-up', amount: 500),
        ],
        createdAt: now.subtract(const Duration(hours: 12)),
      ),
      Tournament(
        id: 't_lw_2v2_user',
        title: 'Shadow Night 2v2 Custom',
        mode: GameMode.loneWolf,
        subMode: SubMode.twoVsTwo,
        matchFormat: 'Lone Wolf 2v2 • Limited Ammo',
        description: 'Community-hosted 2v2 Lone Wolf contest by ShadowGaming.',
        rules: '1. Limited Gloo Wall.\n2. Fair play required.',
        startTime: now.add(const Duration(days: 1, hours: 5)),
        registrationCloseTime: now.add(const Duration(days: 1, hours: 4)),
        prizePool: 1500,
        entryFee: 50,
        feePerTeam: true,
        maxParticipants: 8,
        joinedCount: 3,
        teamSize: 2,
        status: TournamentStatus.upcoming,
        isUserContest: true,
        approvalStatus: ApprovalStatus.approved,
        organizerId: 'user_shadow',
        organizerName: 'ShadowGaming',
        prizeDistribution: const [
          PrizeTier(rank: '1st Team', amount: 1500),
        ],
        createdAt: now.subtract(const Duration(hours: 8)),
      ),
      Tournament(
        id: 't_cs_4v4',
        title: 'Pokhara Clash Squad 4v4 Series',
        mode: GameMode.clashSquad,
        subMode: SubMode.fourVsFour,
        matchFormat: 'CS Custom • 13 Rounds • Limited Ammo',
        description: 'Tactical 4v4 Clash Squad knockout tournament with live finals.',
        rules: '1. No Double Vector / No M1887 spam.\n2. Unlimited Gloo Wall OFF.\n3. PC/Emulator strictly prohibited.',
        startTime: now.subtract(const Duration(minutes: 25)),
        registrationCloseTime: now.subtract(const Duration(hours: 1)),
        prizePool: 15000,
        entryFee: 200,
        feePerTeam: true,
        maxParticipants: 16,
        joinedCount: 16,
        teamSize: 4,
        status: TournamentStatus.ongoing,
        isFeatured: true,
        organizerId: 'user_admin',
        organizerName: 'Tournament Nepal Official',
        roomId: '88492014',
        roomPassword: 'TN4V4',
        roomReleased: true,
        prizeDistribution: const [
          PrizeTier(rank: '1st Squad', amount: 10000),
          PrizeTier(rank: '2nd Squad', amount: 5000),
        ],
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      Tournament(
        id: 't_cs_pending',
        title: 'Butwal Friday CS 4v4',
        mode: GameMode.clashSquad,
        subMode: SubMode.fourVsFour,
        matchFormat: 'CS Custom • 7 Rounds',
        description: 'Pending admin approval community Clash Squad contest.',
        rules: 'Standard CS competitive rules.',
        startTime: now.add(const Duration(days: 2)),
        registrationCloseTime: now.add(const Duration(days: 1, hours: 22)),
        prizePool: 4000,
        entryFee: 100,
        feePerTeam: true,
        maxParticipants: 8,
        joinedCount: 0,
        teamSize: 4,
        status: TournamentStatus.upcoming,
        isUserContest: true,
        approvalStatus: ApprovalStatus.pendingApproval,
        organizerId: 'user_ffking',
        organizerName: 'FF_King',
        prizeDistribution: const [
          PrizeTier(rank: '1st Squad', amount: 4000),
        ],
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      Tournament(
        id: 't_completed_1',
        title: 'Everest Weekend Cup #12',
        mode: GameMode.freeFire,
        subMode: SubMode.squad,
        matchFormat: 'Bermuda + Purgatory',
        description: 'Completed weekend squad championship.',
        rules: 'Standard BR rules.',
        startTime: now.subtract(const Duration(days: 2)),
        registrationCloseTime: now.subtract(const Duration(days: 2, hours: 1)),
        prizePool: 50000,
        entryFee: 100,
        feePerTeam: true,
        maxParticipants: 48,
        joinedCount: 48,
        teamSize: 4,
        status: TournamentStatus.completed,
        organizerId: 'user_admin',
        organizerName: 'Tournament Nepal Official',
        prizeDistribution: const [
          PrizeTier(rank: '1st', amount: 25000),
          PrizeTier(rank: '2nd', amount: 15000),
          PrizeTier(rank: '3rd', amount: 10000),
        ],
        createdAt: now.subtract(const Duration(days: 5)),
      ),
    ]);

    _registrations.add(
      Registration(
        id: 'reg_seed_1',
        tournamentId: 't_cs_4v4',
        tournamentTitle: 'Pokhara Clash Squad 4v4 Series',
        userId: player.uid,
        playerName: player.username,
        freeFireUid: player.freeFireUid!,
        teamName: 'Shadow Squad NP',
        teamLeader: 'ShadowGaming',
        teammateUids: const ['2847591023', '3910293847', '4819203847', '5918273645'],
        contactPhone: '9841234567',
        amountPaid: 200,
        transactionId: 'tx_seed_entry',
        status: RegistrationStatus.confirmed,
        createdAt: now.subtract(const Duration(hours: 10)),
      ),
    );

    _teams.add(
      Team(
        id: 'team_1',
        ownerUid: player.uid,
        name: 'Shadow Squad NP',
        tag: 'SHDW',
        members: const [
          TeamMember(name: 'ShadowGaming', freeFireUid: '2847591023', role: 'Leader'),
          TeamMember(name: 'KiranFF', freeFireUid: '3910293847', role: 'Rusher'),
          TeamMember(name: 'SumanOP', freeFireUid: '4819203847', role: 'Sniper'),
          TeamMember(name: 'RohanNP', freeFireUid: '5918273645', role: 'Support'),
        ],
        createdAt: now.subtract(const Duration(days: 10)),
      ),
    );

    _matches.addAll([
      MatchModel(
        id: 'm_live_1',
        tournamentId: 't_cs_4v4',
        tournamentTitle: 'Pokhara Clash Squad 4v4 Series',
        roundName: 'Semi-Final 1',
        teamA: 'Team Alpha',
        teamB: 'Team Bravo',
        scoreA: 1,
        scoreB: 0,
        state: MatchState.live,
        scheduledAt: now.subtract(const Duration(minutes: 20)),
        streamOrWatchNote: 'Live room match in progress — Round 6',
      ),
      MatchModel(
        id: 'm_upcoming_1',
        tournamentId: 't_nepal_cup',
        tournamentTitle: 'Nepal Free Fire Cup',
        roundName: 'Grand Lobby A',
        teamA: 'Top 12 Squads',
        teamB: 'Bermuda Map 1',
        state: MatchState.upcoming,
        scheduledAt: now.add(const Duration(hours: 3, minutes: 30)),
      ),
      MatchModel(
        id: 'm_completed_1',
        tournamentId: 't_completed_1',
        tournamentTitle: 'Everest Weekend Cup #12',
        roundName: 'Finals',
        teamA: 'FF_King Squad',
        teamB: 'RDX_Nepal',
        scoreA: 2,
        scoreB: 1,
        state: MatchState.completed,
        scheduledAt: now.subtract(const Duration(days: 2)),
        winnerName: 'FF_King',
        standings: const [
          MatchStanding(rank: 1, participantName: 'FF_King', kills: 18, points: 45, prizeWon: 25000, prizeDistributed: true),
          MatchStanding(rank: 2, participantName: 'RDX_Nepal', kills: 14, points: 36, prizeWon: 15000, prizeDistributed: true),
          MatchStanding(rank: 3, participantName: 'GamerBoy', kills: 11, points: 29, prizeWon: 10000, prizeDistributed: true),
        ],
      ),
    ]);

    _winners.addAll(const [
      RecentWinner(id: 'w1', rank: 1, playerName: 'FF_King', prizeWon: 25000, tournamentName: 'Everest Weekend Cup #12'),
      RecentWinner(id: 'w2', rank: 2, playerName: 'RDX_Nepal', prizeWon: 15000, tournamentName: 'Everest Weekend Cup #12'),
      RecentWinner(id: 'w3', rank: 3, playerName: 'GamerBoy', prizeWon: 10000, tournamentName: 'Everest Weekend Cup #12'),
    ]);

    _transactions.addAll([
      WalletTransaction(
        id: 'tx_1',
        userId: player.uid,
        type: TransactionType.deposit,
        amount: 500,
        status: TransactionStatus.completed,
        description: 'eSewa Deposit Verified',
        referenceId: 'ESW-99281',
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      WalletTransaction(
        id: 'tx_seed_entry',
        userId: player.uid,
        type: TransactionType.entryFee,
        amount: 200,
        status: TransactionStatus.completed,
        description: 'Entry: Pokhara Clash Squad 4v4 Series',
        referenceId: 't_cs_4v4',
        createdAt: now.subtract(const Duration(hours: 10)),
      ),
      WalletTransaction(
        id: 'tx_pending_dep',
        userId: player.uid,
        type: TransactionType.deposit,
        amount: 500,
        status: TransactionStatus.pending,
        description: 'Khalti Deposit (Pending Admin Review)',
        referenceId: 'KHL-44120',
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
    ]);

    _paymentRequests.add(
      PaymentRequest(
        id: 'pay_req_1',
        userId: player.uid,
        username: player.username,
        amount: 500,
        provider: PaymentProvider.khalti,
        referenceCode: 'KHL-44120',
        status: RequestStatus.pending,
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
    );

    _notifications.addAll([
      AppNotification(
        id: 'n1',
        userId: player.uid,
        title: 'Room ID & Password Released',
        body: 'Pokhara Clash Squad 4v4 Series Room ID: 88492014 is now available in My Contests.',
        category: NotificationCategory.roomRelease,
        createdAt: now.subtract(const Duration(minutes: 35)),
      ),
      AppNotification(
        id: 'n2',
        userId: player.uid,
        title: 'Deposit Submitted',
        body: 'Your Khalti deposit of Rs. 500 (Ref: KHL-44120) is pending admin verification.',
        category: NotificationCategory.payment,
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      AppNotification(
        id: 'n3',
        userId: player.uid,
        title: 'Nepal Free Fire Cup Starts Soon',
        body: 'Only 8 slots left for the Rs. 50,000 Nepal Free Fire Cup!',
        category: NotificationCategory.announcement,
        isRead: true,
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
    ]);

    _announcements.addAll([
      Announcement(
        id: 'ann_1',
        title: 'Nepal Free Fire Cup Season 4',
        message: 'Registrations closing soon! Make sure all 4 squad UIDs are verified before lobby lock.',
        isPinned: true,
        createdAt: now.subtract(const Duration(hours: 4)),
      ),
      Announcement(
        id: 'ann_2',
        title: 'Fair-Play Anti-Hack Policy',
        message: 'Emulators, config files, and teaming in Solo result in immediate account ban & prize forfeiture.',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ]);
  }

  Stream<T> _withInitial<T>(T initial, Stream<T> updates) async* {
    yield initial;
    yield* updates;
  }

  void _notifyAll() {
    _userCtrl.add(_currentUser);
    _allUsersCtrl.add(List.unmodifiable(_users));
    _tournamentsCtrl.add(List.unmodifiable(_tournaments));
    _registrationsCtrl.add(List.unmodifiable(_registrations));
    _teamsCtrl.add(List.unmodifiable(_teams));
    _matchesCtrl.add(List.unmodifiable(_matches));
    _winnersCtrl.add(List.unmodifiable(_winners));
    _walletCtrl.add(Map.unmodifiable(_balances));
    _txCtrl.add(List.unmodifiable(_transactions));
    _paymentsCtrl.add(List.unmodifiable(_paymentRequests));
    _withdrawalsCtrl.add(List.unmodifiable(_withdrawals));
    _notificationsCtrl.add(List.unmodifiable(_notifications));
    _announcementsCtrl.add(List.unmodifiable(_announcements));
    _settingsCtrl.add(_settings);
  }

  void _pushNotification(String userId, String title, String body, NotificationCategory cat) {
    _notifications.insert(
      0,
      AppNotification(
        id: _uuid.v4(),
        userId: userId,
        title: title,
        body: body,
        category: cat,
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Stream<AppUser?> watchCurrentUser() => _withInitial(_currentUser, _userCtrl.stream);

  @override
  Future<ActionResult<AppUser>> login({required String email, required String password}) async {
    await Future.delayed(const Duration(milliseconds: 350));
    final normalized = email.trim().toLowerCase();
    final idx = _users.indexWhere((u) => u.email.toLowerCase() == normalized);
    if (idx == -1 || _passwords[normalized] != password) {
      return ActionResult.fail('Invalid email or password.');
    }
    final user = _users[idx];
    if (user.isBanned) {
      return ActionResult.fail('Account suspended: ${user.banReason ?? "Violation of fair-play rules"}');
    }
    _currentUser = user;
    _notifyAll();
    return ActionResult.ok('Welcome back, ${user.username}!', user);
  }

  @override
  Future<ActionResult<AppUser>> register({
    required String username,
    required String email,
    required String password,
    String? freeFireUid,
    String? referralCode,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final normalized = email.trim().toLowerCase();
    if (_users.any((u) => u.email.toLowerCase() == normalized)) {
      return ActionResult.fail('An account with this email already exists.');
    }
    if (_users.any((u) => u.username.toLowerCase() == username.trim().toLowerCase())) {
      return ActionResult.fail('This username is already taken.');
    }
    if (freeFireUid != null &&
        freeFireUid.isNotEmpty &&
        _users.any((u) => u.freeFireUid == freeFireUid.trim())) {
      return ActionResult.fail('This Free Fire UID is already linked to another account.');
    }

    final uid = 'user_${_uuid.v4().substring(0, 8)}';
    final tnNumber = 10000 + (_users.length * 137) % 89999;
    final newUser = AppUser(
      uid: uid,
      tnId: 'TN$tnNumber',
      username: username.trim(),
      email: normalized,
      freeFireUid: freeFireUid?.trim().isEmpty == true ? null : freeFireUid?.trim(),
      emailVerified: false,
      referralCode: '${username.trim().toUpperCase().replaceAll(' ', '')}$tnNumber'.substring(0, 8),
      referredBy: referralCode?.trim().isEmpty == true ? null : referralCode?.trim(),
      createdAt: DateTime.now(),
    );

    _users.add(newUser);
    _passwords[normalized] = password;
    final initialBonus =
        (_settings.referralEnabled && (referralCode?.trim().isNotEmpty ?? false))
            ? _settings.referralBonusNpr
            : 0.0;
    _balances[uid] = WalletBalance(userId: uid, available: initialBonus, pending: 0, updatedAt: DateTime.now());
    if (initialBonus > 0) {
      _transactions.insert(
        0,
        WalletTransaction(
          id: _uuid.v4(),
          userId: uid,
          type: TransactionType.referralBonus,
          amount: initialBonus,
          status: TransactionStatus.completed,
          description: 'Referral welcome bonus ($referralCode)',
          createdAt: DateTime.now(),
        ),
      );
    }
    _pushNotification(
      uid,
      'Welcome to Tournament Nepal!',
      'Verify your email and add your Free Fire UID to start competing.',
      NotificationCategory.announcement,
    );
    _currentUser = newUser;
    _notifyAll();
    return ActionResult.ok('Account created! Please verify your email.', newUser);
  }

  @override
  Future<ActionResult<void>> logout() async {
    _currentUser = null;
    _notifyAll();
    return ActionResult.ok('Logged out successfully.');
  }

  @override
  Future<ActionResult<void>> sendPasswordReset(String email) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final exists = _users.any((u) => u.email.toLowerCase() == email.trim().toLowerCase());
    if (!exists) {
      return ActionResult.fail('No account found for that email address.');
    }
    return ActionResult.ok('Password reset link sent to $email.');
  }

  @override
  Future<ActionResult<void>> sendEmailVerification() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return ActionResult.ok('Verification email sent.');
  }

  @override
  Future<ActionResult<void>> verifyEmailDemoOnly() async {
    if (_currentUser == null) return ActionResult.fail('Not logged in.');
    final updated = _currentUser!.copyWith(emailVerified: true);
    final idx = _users.indexWhere((u) => u.uid == updated.uid);
    if (idx != -1) _users[idx] = updated;
    _currentUser = updated;
    _notifyAll();
    return ActionResult.ok('Email verified!');
  }

  @override
  Future<ActionResult<AppUser>> updateProfile({
    String? username,
    String? freeFireUid,
    String? phone,
    String? avatarPath,
  }) async {
    if (_currentUser == null) return ActionResult.fail('Please log in first.');
    final updated = _currentUser!.copyWith(
      username: username?.trim().isNotEmpty == true ? username!.trim() : null,
      freeFireUid: freeFireUid?.trim().isNotEmpty == true ? freeFireUid!.trim() : null,
      phone: phone?.trim().isNotEmpty == true ? phone!.trim() : null,
      avatarUrl: avatarPath ?? _currentUser!.avatarUrl,
    );
    final idx = _users.indexWhere((u) => u.uid == updated.uid);
    if (idx != -1) _users[idx] = updated;
    _currentUser = updated;
    _notifyAll();
    return ActionResult.ok('Profile updated.', updated);
  }

  @override
  Future<ActionResult<void>> toggleFavoriteTournament(String tournamentId) async {
    if (_currentUser == null) return ActionResult.fail('Please log in first.');
    final favs = List<String>.from(_currentUser!.favoriteTournamentIds);
    if (favs.contains(tournamentId)) {
      favs.remove(tournamentId);
    } else {
      favs.add(tournamentId);
    }
    final updated = _currentUser!.copyWith(favoriteTournamentIds: favs);
    final idx = _users.indexWhere((u) => u.uid == updated.uid);
    if (idx != -1) _users[idx] = updated;
    _currentUser = updated;
    _notifyAll();
    return ActionResult.ok('Favorites updated.');
  }

  @override
  Stream<List<Tournament>> watchTournaments() =>
      _withInitial(List.unmodifiable(_tournaments), _tournamentsCtrl.stream);

  @override
  Future<ActionResult<Tournament>> createUserContest(Tournament contest) async {
    if (_currentUser == null) return ActionResult.fail('Please log in first.');
    if (_currentUser!.isBanned) return ActionResult.fail('Suspended users cannot create contests.');

    final pendingContest = Tournament(
      id: 'contest_${_uuid.v4().substring(0, 8)}',
      title: contest.title,
      mode: contest.mode,
      subMode: contest.subMode,
      matchFormat: contest.matchFormat,
      description: contest.description,
      rules: contest.rules,
      startTime: contest.startTime,
      registrationCloseTime: contest.registrationCloseTime,
      prizePool: contest.prizePool,
      entryFee: contest.entryFee,
      feePerTeam: contest.feePerTeam,
      maxParticipants: contest.maxParticipants,
      joinedCount: 0,
      teamSize: contest.teamSize,
      status: TournamentStatus.upcoming,
      approvalStatus: ApprovalStatus.pendingApproval, // Always pending admin approval
      isUserContest: true,
      organizerId: _currentUser!.uid,
      organizerName: _currentUser!.username,
      bannerUrl: contest.bannerUrl,
      prizeDistribution: contest.prizeDistribution,
      createdAt: DateTime.now(),
    );

    _tournaments.insert(0, pendingContest);
    final updatedUser = _currentUser!.copyWith(
      createdContestsCount: _currentUser!.createdContestsCount + 1,
    );
    final idx = _users.indexWhere((u) => u.uid == updatedUser.uid);
    if (idx != -1) _users[idx] = updatedUser;
    _currentUser = updatedUser;

    _pushNotification(
      _currentUser!.uid,
      'Contest Submitted for Approval',
      '"${pendingContest.title}" is pending administrator review.',
      NotificationCategory.contestApproval,
    );
    _pushNotification(
      'user_admin',
      'New Contest Pending Approval',
      '${_currentUser!.username} submitted "${pendingContest.title}".',
      NotificationCategory.contestApproval,
    );
    _notifyAll();
    return ActionResult.ok('Contest submitted for admin approval!', pendingContest);
  }

  @override
  Stream<List<Registration>> watchUserRegistrations(String userId) => _withInitial(
        _registrations.where((r) => r.userId == userId).toList(),
        _registrationsCtrl.stream.map((list) => list.where((r) => r.userId == userId).toList()),
      );

  @override
  Stream<List<Registration>> watchTournamentRegistrations(String tournamentId) => _withInitial(
        _registrations.where((r) => r.tournamentId == tournamentId).toList(),
        _registrationsCtrl.stream
            .map((list) => list.where((r) => r.tournamentId == tournamentId).toList()),
      );

  @override
  Future<ActionResult<Registration>> registerForTournament({
    required String tournamentId,
    required String playerName,
    required String freeFireUid,
    String? teamName,
    String? teamLeader,
    List<String> teammateUids = const [],
    String? contactPhone,
  }) async {
    await Future.delayed(const Duration(milliseconds: 350));
    final user = _currentUser;
    if (user == null) return ActionResult.fail('Please log in to enter tournaments.');
    if (user.isBanned) return ActionResult.fail('Your account is suspended.');

    final tIdx = _tournaments.indexWhere((t) => t.id == tournamentId);
    if (tIdx == -1) return ActionResult.fail('Tournament not found.');
    final t = _tournaments[tIdx];

    if (t.approvalStatus != ApprovalStatus.approved) {
      return ActionResult.fail('This contest is not approved yet.');
    }
    if (t.status != TournamentStatus.upcoming && t.status != TournamentStatus.liveSoon) {
      return ActionResult.fail('Registration is closed for this tournament.');
    }
    if (DateTime.now().isAfter(t.registrationCloseTime)) {
      return ActionResult.fail('Registration deadline has passed.');
    }
    if (t.isFull) {
      return ActionResult.fail('Tournament is full. No slots remaining.');
    }
    final alreadyJoined = _registrations.any(
      (r) =>
          r.tournamentId == tournamentId &&
          r.userId == user.uid &&
          r.status != RegistrationStatus.cancelled &&
          r.status != RegistrationStatus.rejected,
    );
    if (alreadyJoined) {
      return ActionResult.fail('You are already registered for this tournament.');
    }

    final balance = _balances[user.uid] ??
        WalletBalance(userId: user.uid, available: 0, pending: 0, updatedAt: DateTime.now());
    if (balance.available < t.entryFee) {
      return ActionResult.fail(
        'Insufficient wallet balance (Rs. ${balance.available.toStringAsFixed(0)}). Entry fee is Rs. ${t.entryFee.toStringAsFixed(0)}. Please deposit first.',
      );
    }

    // Atomic-style update: deduct wallet, record transaction, increment slot, save registration
    final txId = 'tx_${_uuid.v4().substring(0, 8)}';
    if (t.entryFee > 0) {
      _balances[user.uid] = balance.copyWith(
        available: balance.available - t.entryFee,
        updatedAt: DateTime.now(),
      );
      _transactions.insert(
        0,
        WalletTransaction(
          id: txId,
          userId: user.uid,
          type: TransactionType.entryFee,
          amount: t.entryFee,
          status: TransactionStatus.completed,
          description: 'Entry: ${t.title}',
          referenceId: t.id,
          createdAt: DateTime.now(),
        ),
      );
    }

    _tournaments[tIdx] = t.copyWith(joinedCount: t.joinedCount + 1);

    final reg = Registration(
      id: 'reg_${_uuid.v4().substring(0, 8)}',
      tournamentId: t.id,
      tournamentTitle: t.title,
      userId: user.uid,
      playerName: playerName.trim(),
      freeFireUid: freeFireUid.trim(),
      teamName: teamName?.trim(),
      teamLeader: teamLeader?.trim(),
      teammateUids: teammateUids,
      contactPhone: contactPhone?.trim(),
      amountPaid: t.entryFee,
      transactionId: t.entryFee > 0 ? txId : null,
      status: RegistrationStatus.confirmed,
      createdAt: DateTime.now(),
    );
    _registrations.insert(0, reg);

    final updatedUser = user.copyWith(tournamentsJoined: user.tournamentsJoined + 1);
    final uIdx = _users.indexWhere((u) => u.uid == user.uid);
    if (uIdx != -1) _users[uIdx] = updatedUser;
    _currentUser = updatedUser;

    _pushNotification(
      user.uid,
      'Registration Confirmed!',
      'You are registered for ${t.title}. Room ID will be shared before match start.',
      NotificationCategory.registration,
    );
    _notifyAll();
    return ActionResult.ok('Successfully entered ${t.title}!', reg);
  }

  @override
  Future<ActionResult<void>> cancelRegistration(String registrationId) async {
    final idx = _registrations.indexWhere((r) => r.id == registrationId);
    if (idx == -1) return ActionResult.fail('Registration not found.');
    final reg = _registrations[idx];
    if (_currentUser?.uid != reg.userId && _currentUser?.isAdmin != true) {
      return ActionResult.fail('Unauthorized.');
    }
    _registrations[idx] = reg.copyWith(status: RegistrationStatus.cancelled);
    final tIdx = _tournaments.indexWhere((t) => t.id == reg.tournamentId);
    if (tIdx != -1 && _tournaments[tIdx].joinedCount > 0) {
      _tournaments[tIdx] = _tournaments[tIdx].copyWith(
        joinedCount: _tournaments[tIdx].joinedCount - 1,
      );
    }
    _notifyAll();
    return ActionResult.ok('Registration cancelled.');
  }

  @override
  Stream<List<Team>> watchUserTeams(String userId) => _withInitial(
        _teams.where((t) => t.ownerUid == userId).toList(),
        _teamsCtrl.stream.map((list) => list.where((t) => t.ownerUid == userId).toList()),
      );

  @override
  Future<ActionResult<Team>> saveTeam({
    String? existingId,
    required String name,
    required String tag,
    required List<TeamMember> members,
  }) async {
    final user = _currentUser;
    if (user == null) return ActionResult.fail('Please log in.');
    if (existingId != null) {
      final idx = _teams.indexWhere((t) => t.id == existingId && t.ownerUid == user.uid);
      if (idx != -1) {
        final updated = Team(
          id: existingId,
          ownerUid: user.uid,
          name: name.trim(),
          tag: tag.trim().toUpperCase(),
          members: members,
          createdAt: _teams[idx].createdAt,
        );
        _teams[idx] = updated;
        _notifyAll();
        return ActionResult.ok('Team updated.', updated);
      }
    }
    final team = Team(
      id: 'team_${_uuid.v4().substring(0, 8)}',
      ownerUid: user.uid,
      name: name.trim(),
      tag: tag.trim().toUpperCase(),
      members: members,
      createdAt: DateTime.now(),
    );
    _teams.insert(0, team);
    _notifyAll();
    return ActionResult.ok('Team created.', team);
  }

  @override
  Future<ActionResult<void>> deleteTeam(String teamId) async {
    _teams.removeWhere((t) => t.id == teamId && t.ownerUid == _currentUser?.uid);
    _notifyAll();
    return ActionResult.ok('Team deleted.');
  }

  @override
  Stream<List<MatchModel>> watchMatches() =>
      _withInitial(List.unmodifiable(_matches), _matchesCtrl.stream);

  @override
  Stream<List<RecentWinner>> watchRecentWinners() =>
      _withInitial(List.unmodifiable(_winners), _winnersCtrl.stream);

  @override
  Stream<WalletBalance> watchWalletBalance(String userId) => _withInitial(
        _balances[userId] ??
            WalletBalance(userId: userId, available: 0, pending: 0, updatedAt: DateTime.now()),
        _walletCtrl.stream.map(
          (map) =>
              map[userId] ??
              WalletBalance(userId: userId, available: 0, pending: 0, updatedAt: DateTime.now()),
        ),
      );

  @override
  Stream<List<WalletTransaction>> watchTransactions(String userId) => _withInitial(
        _transactions.where((t) => t.userId == userId).toList(),
        _txCtrl.stream.map((list) => list.where((t) => t.userId == userId).toList()),
      );

  @override
  Stream<List<PaymentRequest>> watchUserPaymentRequests(String userId) => _withInitial(
        _paymentRequests.where((p) => p.userId == userId).toList(),
        _paymentsCtrl.stream.map((list) => list.where((p) => p.userId == userId).toList()),
      );

  @override
  Stream<List<WithdrawalRequest>> watchUserWithdrawals(String userId) => _withInitial(
        _withdrawals.where((w) => w.userId == userId).toList(),
        _withdrawalsCtrl.stream.map((list) => list.where((w) => w.userId == userId).toList()),
      );

  @override
  Future<ActionResult<PaymentRequest>> submitDepositRequest({
    required double amount,
    required PaymentProvider provider,
    required String referenceCode,
    String? proofImagePath,
  }) async {
    final user = _currentUser;
    if (user == null) return ActionResult.fail('Please log in.');

    // Never auto-approve manual payment uploads.
    final req = PaymentRequest(
      id: 'pay_${_uuid.v4().substring(0, 8)}',
      userId: user.uid,
      username: user.username,
      amount: amount,
      provider: provider,
      referenceCode: referenceCode.trim(),
      proofImagePath: proofImagePath,
      status: RequestStatus.pending,
      createdAt: DateTime.now(),
    );
    _paymentRequests.insert(0, req);

    final bal = _balances[user.uid] ??
        WalletBalance(userId: user.uid, available: 0, pending: 0, updatedAt: DateTime.now());
    _balances[user.uid] = bal.copyWith(pending: bal.pending + amount, updatedAt: DateTime.now());

    _transactions.insert(
      0,
      WalletTransaction(
        id: _uuid.v4(),
        userId: user.uid,
        type: TransactionType.deposit,
        amount: amount,
        status: TransactionStatus.pending,
        description: '${provider.label} Deposit (Pending Verification)',
        referenceId: referenceCode.trim(),
        createdAt: DateTime.now(),
      ),
    );
    _pushNotification(
      user.uid,
      'Deposit Pending Verification',
      'Your ${provider.label} deposit of Rs. ${amount.toStringAsFixed(0)} is awaiting admin verification.',
      NotificationCategory.payment,
    );
    _notifyAll();
    return ActionResult.ok('Deposit request submitted! Awaiting admin verification.', req);
  }

  @override
  Future<ActionResult<WithdrawalRequest>> submitWithdrawalRequest({
    required double amount,
    required PaymentProvider provider,
    required String accountNumber,
    required String accountHolderName,
  }) async {
    final user = _currentUser;
    if (user == null) return ActionResult.fail('Please log in.');

    final bal = _balances[user.uid] ??
        WalletBalance(userId: user.uid, available: 0, pending: 0, updatedAt: DateTime.now());
    if (bal.available < amount) {
      return ActionResult.fail('Insufficient available balance.');
    }

    _balances[user.uid] = bal.copyWith(
      available: bal.available - amount,
      pending: bal.pending + amount,
      updatedAt: DateTime.now(),
    );

    final req = WithdrawalRequest(
      id: 'wd_${_uuid.v4().substring(0, 8)}',
      userId: user.uid,
      username: user.username,
      amount: amount,
      provider: provider,
      accountNumber: accountNumber.trim(),
      accountHolderName: accountHolderName.trim(),
      status: RequestStatus.pending,
      createdAt: DateTime.now(),
    );
    _withdrawals.insert(0, req);

    _transactions.insert(
      0,
      WalletTransaction(
        id: _uuid.v4(),
        userId: user.uid,
        type: TransactionType.withdrawal,
        amount: amount,
        status: TransactionStatus.pending,
        description: 'Withdrawal to ${provider.label} ($accountNumber)',
        referenceId: req.id,
        createdAt: DateTime.now(),
      ),
    );
    _notifyAll();
    return ActionResult.ok('Withdrawal request submitted for review.', req);
  }

  @override
  Stream<List<AppNotification>> watchNotifications(String userId) => _withInitial(
        _notifications.where((n) => n.userId == userId || n.userId == 'ALL').toList(),
        _notificationsCtrl.stream
            .map((list) => list.where((n) => n.userId == userId || n.userId == 'ALL').toList()),
      );

  @override
  Future<void> markNotificationRead(String notificationId) async {
    final idx = _notifications.indexWhere((n) => n.id == notificationId);
    if (idx != -1) {
      _notifications[idx] = _notifications[idx].copyWith(isRead: true);
      _notifyAll();
    }
  }

  @override
  Future<void> markAllNotificationsRead(String userId) async {
    for (var i = 0; i < _notifications.length; i++) {
      if (_notifications[i].userId == userId || _notifications[i].userId == 'ALL') {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }
    _notifyAll();
  }

  @override
  Stream<List<Announcement>> watchAnnouncements() =>
      _withInitial(List.unmodifiable(_announcements), _announcementsCtrl.stream);

  @override
  Stream<AdminSettings> watchAdminSettings() => _withInitial(_settings, _settingsCtrl.stream);

  // ---------------- ADMIN OPERATIONS ----------------

  bool get _isAdmin => _currentUser?.isAdmin == true;

  @override
  Stream<List<AppUser>> watchAllUsers() =>
      _withInitial(List.unmodifiable(_users), _allUsersCtrl.stream);

  @override
  Stream<List<PaymentRequest>> watchAllPaymentRequests() =>
      _withInitial(List.unmodifiable(_paymentRequests), _paymentsCtrl.stream);

  @override
  Stream<List<WithdrawalRequest>> watchAllWithdrawalRequests() =>
      _withInitial(List.unmodifiable(_withdrawals), _withdrawalsCtrl.stream);

  @override
  Future<ActionResult<Tournament>> adminSaveTournament(Tournament tournament) async {
    if (!_isAdmin) return ActionResult.fail('Admin privileges required.');
    final idx = _tournaments.indexWhere((t) => t.id == tournament.id);
    if (idx != -1) {
      _tournaments[idx] = tournament;
      _notifyAll();
      return ActionResult.ok('Tournament updated.', tournament);
    }
    _tournaments.insert(0, tournament);
    _notifyAll();
    return ActionResult.ok('Tournament created.', tournament);
  }

  @override
  Future<ActionResult<void>> adminDeleteTournament(String tournamentId) async {
    if (!_isAdmin) return ActionResult.fail('Admin privileges required.');
    final idx = _tournaments.indexWhere((t) => t.id == tournamentId);
    if (idx == -1) return ActionResult.fail('Tournament not found.');
    if (_tournaments[idx].joinedCount > 0) {
      return ActionResult.fail(
        'Safeguard: Cannot delete a tournament with active participants (${_tournaments[idx].joinedCount}). Cancel it instead.',
      );
    }
    _tournaments.removeAt(idx);
    _notifyAll();
    return ActionResult.ok('Tournament deleted.');
  }

  @override
  Future<ActionResult<void>> adminReleaseRoom({
    required String tournamentId,
    required String roomId,
    required String roomPassword,
  }) async {
    if (!_isAdmin) return ActionResult.fail('Admin privileges required.');
    final idx = _tournaments.indexWhere((t) => t.id == tournamentId);
    if (idx == -1) return ActionResult.fail('Tournament not found.');
    _tournaments[idx] = _tournaments[idx].copyWith(
      roomId: roomId.trim(),
      roomPassword: roomPassword.trim(),
      roomReleased: true,
    );
    for (final reg in _registrations.where((r) => r.tournamentId == tournamentId)) {
      _pushNotification(
        reg.userId,
        'Room ID & Password Released',
        '${_tournaments[idx].title}: Room ID ${roomId.trim()} is live! Check My Contests.',
        NotificationCategory.roomRelease,
      );
    }
    _notifyAll();
    return ActionResult.ok('Room ID & Password released to registered players.');
  }

  @override
  Future<ActionResult<void>> adminReviewContest({
    required String tournamentId,
    required bool approve,
    String? reason,
  }) async {
    if (!_isAdmin) return ActionResult.fail('Admin privileges required.');
    final idx = _tournaments.indexWhere((t) => t.id == tournamentId);
    if (idx == -1) return ActionResult.fail('Contest not found.');
    final c = _tournaments[idx];
    if (c.organizerId == _currentUser?.uid) {
      return ActionResult.fail('Admins cannot approve their own user-submitted contest.');
    }
    _tournaments[idx] = c.copyWith(
      approvalStatus: approve ? ApprovalStatus.approved : ApprovalStatus.rejected,
    );
    _pushNotification(
      c.organizerId,
      approve ? 'Contest Approved!' : 'Contest Rejected',
      approve
          ? 'Your contest "${c.title}" is now live for players to join.'
          : 'Your contest "${c.title}" was rejected: ${reason ?? "Does not meet guidelines"}',
      NotificationCategory.contestApproval,
    );
    _notifyAll();
    return ActionResult.ok(approve ? 'Contest approved.' : 'Contest rejected.');
  }

  @override
  Future<ActionResult<void>> adminReviewPayment({
    required String requestId,
    required bool approve,
    String? note,
  }) async {
    if (!_isAdmin) return ActionResult.fail('Admin privileges required.');
    final idx = _paymentRequests.indexWhere((p) => p.id == requestId);
    if (idx == -1) return ActionResult.fail('Payment request not found.');
    final req = _paymentRequests[idx];
    if (req.status != RequestStatus.pending) {
      return ActionResult.fail('Payment request already processed.');
    }
    _paymentRequests[idx] = req.copyWith(
      status: approve ? RequestStatus.approved : RequestStatus.rejected,
      adminNote: note,
    );

    final bal = _balances[req.userId] ??
        WalletBalance(userId: req.userId, available: 0, pending: 0, updatedAt: DateTime.now());
    final newPending = (bal.pending - req.amount).clamp(0.0, double.infinity);
    _balances[req.userId] = bal.copyWith(
      available: approve ? bal.available + req.amount : bal.available,
      pending: newPending,
      updatedAt: DateTime.now(),
    );

    _transactions.insert(
      0,
      WalletTransaction(
        id: _uuid.v4(),
        userId: req.userId,
        type: TransactionType.deposit,
        amount: req.amount,
        status: approve ? TransactionStatus.completed : TransactionStatus.rejected,
        description: approve
            ? '${req.provider.label} Deposit Approved (${req.referenceCode})'
            : '${req.provider.label} Deposit Rejected: ${note ?? "Invalid proof"}',
        referenceId: req.referenceCode,
        createdAt: DateTime.now(),
      ),
    );
    _pushNotification(
      req.userId,
      approve ? 'Deposit Approved' : 'Deposit Rejected',
      approve
          ? 'Rs. ${req.amount.toStringAsFixed(0)} has been credited to your wallet.'
          : 'Your deposit of Rs. ${req.amount.toStringAsFixed(0)} was rejected: ${note ?? "Verification failed"}',
      NotificationCategory.payment,
    );
    _notifyAll();
    return ActionResult.ok(approve ? 'Deposit approved and credited.' : 'Deposit rejected.');
  }

  @override
  Future<ActionResult<void>> adminReviewWithdrawal({
    required String requestId,
    required bool approve,
    String? note,
  }) async {
    if (!_isAdmin) return ActionResult.fail('Admin privileges required.');
    final idx = _withdrawals.indexWhere((w) => w.id == requestId);
    if (idx == -1) return ActionResult.fail('Withdrawal request not found.');
    final req = _withdrawals[idx];
    if (req.status != RequestStatus.pending) {
      return ActionResult.fail('Withdrawal already processed.');
    }
    _withdrawals[idx] = req.copyWith(
      status: approve ? RequestStatus.approved : RequestStatus.rejected,
      adminNote: note,
    );

    final bal = _balances[req.userId] ??
        WalletBalance(userId: req.userId, available: 0, pending: 0, updatedAt: DateTime.now());
    final newPending = (bal.pending - req.amount).clamp(0.0, double.infinity);
    _balances[req.userId] = bal.copyWith(
      available: approve ? bal.available : bal.available + req.amount,
      pending: newPending,
      updatedAt: DateTime.now(),
    );

    _pushNotification(
      req.userId,
      approve ? 'Withdrawal Paid' : 'Withdrawal Rejected',
      approve
          ? 'Rs. ${req.amount.toStringAsFixed(0)} sent to ${req.provider.label} (${req.accountNumber}).'
          : 'Withdrawal of Rs. ${req.amount.toStringAsFixed(0)} returned to wallet: ${note ?? "Check account details"}',
      NotificationCategory.payment,
    );
    _notifyAll();
    return ActionResult.ok(approve ? 'Withdrawal marked as paid.' : 'Withdrawal rejected & refunded.');
  }

  @override
  Future<ActionResult<void>> adminUpdateMatchResult(MatchModel match) async {
    if (!_isAdmin) return ActionResult.fail('Admin privileges required.');
    final idx = _matches.indexWhere((m) => m.id == match.id);
    if (idx != -1) {
      _matches[idx] = match;
    } else {
      _matches.insert(0, match);
    }
    _notifyAll();
    return ActionResult.ok('Match result saved.');
  }

  @override
  Future<ActionResult<void>> adminDistributePrizes(String matchId) async {
    if (!_isAdmin) return ActionResult.fail('Admin privileges required.');
    final idx = _matches.indexWhere((m) => m.id == matchId);
    if (idx == -1) return ActionResult.fail('Match not found.');
    final m = _matches[idx];
    final updatedStandings = <MatchStanding>[];
    for (final s in m.standings) {
      if (!s.prizeDistributed && s.prizeWon > 0) {
        final uIdx = _users.indexWhere(
          (u) => u.username.toLowerCase() == s.participantName.toLowerCase(),
        );
        if (uIdx != -1) {
          final u = _users[uIdx];
          final bal = _balances[u.uid] ??
              WalletBalance(userId: u.uid, available: 0, pending: 0, updatedAt: DateTime.now());
          _balances[u.uid] = bal.copyWith(
            available: bal.available + s.prizeWon,
            updatedAt: DateTime.now(),
          );
          _users[uIdx] = u.copyWith(
            totalWins: s.rank == 1 ? u.totalWins + 1 : u.totalWins,
            totalEarnings: u.totalEarnings + s.prizeWon,
          );
          _transactions.insert(
            0,
            WalletTransaction(
              id: _uuid.v4(),
              userId: u.uid,
              type: TransactionType.prizeWin,
              amount: s.prizeWon,
              status: TransactionStatus.completed,
              description: 'Prize #${s.rank}: ${m.tournamentTitle}',
              referenceId: m.id,
              createdAt: DateTime.now(),
            ),
          );
          _pushNotification(
            u.uid,
            'Prize Credited!',
            'Congrats! Rs. ${s.prizeWon.toStringAsFixed(0)} for ${m.tournamentTitle} was added to your wallet.',
            NotificationCategory.result,
          );
        }
      }
      updatedStandings.add(
        MatchStanding(
          rank: s.rank,
          participantName: s.participantName,
          freeFireUid: s.freeFireUid,
          kills: s.kills,
          points: s.points,
          prizeWon: s.prizeWon,
          prizeDistributed: true,
        ),
      );
    }
    _matches[idx] = m.copyWith(standings: updatedStandings);
    _notifyAll();
    return ActionResult.ok('Prizes distributed to winners.');
  }

  @override
  Future<ActionResult<void>> adminToggleUserBan({
    required String userId,
    required bool ban,
    String? reason,
  }) async {
    if (!_isAdmin) return ActionResult.fail('Admin privileges required.');
    final idx = _users.indexWhere((u) => u.uid == userId);
    if (idx == -1) return ActionResult.fail('User not found.');
    if (_users[idx].isAdmin) return ActionResult.fail('Cannot ban an administrator.');
    _users[idx] = _users[idx].copyWith(isBanned: ban, banReason: ban ? reason : null);
    _notifyAll();
    return ActionResult.ok(ban ? 'User suspended.' : 'User unbanned.');
  }

  @override
  Future<ActionResult<void>> adminPublishAnnouncement({
    required String title,
    required String message,
    bool pinned = false,
  }) async {
    if (!_isAdmin) return ActionResult.fail('Admin privileges required.');
    _announcements.insert(
      0,
      Announcement(
        id: _uuid.v4(),
        title: title.trim(),
        message: message.trim(),
        isPinned: pinned,
        createdAt: DateTime.now(),
      ),
    );
    _notifyAll();
    return ActionResult.ok('Announcement published.');
  }

  @override
  Future<ActionResult<void>> adminSendBroadcastNotification({
    required String title,
    required String body,
  }) async {
    if (!_isAdmin) return ActionResult.fail('Admin privileges required.');
    _pushNotification('ALL', title.trim(), body.trim(), NotificationCategory.announcement);
    _notifyAll();
    return ActionResult.ok('Notification sent to all users.');
  }

  @override
  Future<ActionResult<void>> adminUpdateSettings(AdminSettings settings) async {
    if (!_isAdmin) return ActionResult.fail('Admin privileges required.');
    _settings = settings;
    _notifyAll();
    return ActionResult.ok('Platform settings updated.');
  }

  @override
  Future<ActionResult<void>> adminUpdateRegistrationStatus({
    required String registrationId,
    required RegistrationStatus status,
  }) async {
    if (!_isAdmin) return ActionResult.fail('Admin privileges required.');
    final idx = _registrations.indexWhere((r) => r.id == registrationId);
    if (idx == -1) return ActionResult.fail('Registration not found.');
    _registrations[idx] = _registrations[idx].copyWith(status: status);
    _notifyAll();
    return ActionResult.ok('Registration updated to ${status.label}.');
  }
}
