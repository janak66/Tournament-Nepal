import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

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

/// Production Firebase implementation of [AppRepository].
/// All sensitive operations (registration slot deduction, wallet ledger,
/// payment approval, contest approval, prize distribution, admin roles)
/// execute via Cloud Functions and are enforced by Firestore Security Rules.
class FirebaseRepository implements AppRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  AppUser? _cachedUser;

  @override
  AppUser? get currentUser => _cachedUser;

  @override
  Stream<AppUser?> watchCurrentUser() {
    return _auth.authStateChanges().asyncExpand((fbUser) {
      if (fbUser == null) {
        _cachedUser = null;
        return Stream.value(null);
      }
      return _db.collection('users').doc(fbUser.uid).snapshots().asyncMap((doc) async {
        if (!doc.exists) return null;
        final tokenResult = await fbUser.getIdTokenResult();
        final isAdminClaim = tokenResult.claims?['admin'] == true;
        final user = AppUser.fromMap(
          {...doc.data()!, 'uid': fbUser.uid, 'emailVerified': fbUser.emailVerified},
          isAdminClaim: isAdminClaim,
        );
        _cachedUser = user;
        return user;
      });
    });
  }

  @override
  Future<ActionResult<AppUser>> login({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final doc = await _db.collection('users').doc(cred.user!.uid).get();
      final tokenResult = await cred.user!.getIdTokenResult(true);
      final isAdminClaim = tokenResult.claims?['admin'] == true;
      final user = AppUser.fromMap(
        {...(doc.data() ?? {}), 'uid': cred.user!.uid, 'emailVerified': cred.user!.emailVerified},
        isAdminClaim: isAdminClaim,
      );
      if (user.isBanned) {
        await _auth.signOut();
        return ActionResult.fail('Account suspended: ${user.banReason ?? "Policy violation"}');
      }
      _cachedUser = user;
      return ActionResult.ok('Welcome back, ${user.username}!', user);
    } on FirebaseAuthException catch (e) {
      return ActionResult.fail(e.message ?? 'Login failed.');
    }
  }

  @override
  Future<ActionResult<AppUser>> register({
    required String username,
    required String email,
    required String password,
    String? freeFireUid,
    String? referralCode,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user!.sendEmailVerification();
      final callable = _functions.httpsCallable('createUserProfile');
      await callable.call({
        'username': username.trim(),
        'freeFireUid': freeFireUid?.trim(),
        'referralCode': referralCode?.trim(),
      });
      final doc = await _db.collection('users').doc(cred.user!.uid).get();
      final user = AppUser.fromMap({...(doc.data() ?? {}), 'uid': cred.user!.uid});
      _cachedUser = user;
      return ActionResult.ok('Account created! Verification email sent.', user);
    } on FirebaseAuthException catch (e) {
      return ActionResult.fail(e.message ?? 'Registration failed.');
    } on FirebaseFunctionsException catch (e) {
      return ActionResult.fail(e.message ?? 'Profile creation failed.');
    }
  }

  @override
  Future<ActionResult<void>> logout() async {
    await _auth.signOut();
    _cachedUser = null;
    return ActionResult.ok('Logged out.');
  }

  @override
  Future<ActionResult<void>> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return ActionResult.ok('Password reset email sent.');
    } on FirebaseAuthException catch (e) {
      return ActionResult.fail(e.message ?? 'Could not send reset email.');
    }
  }

  @override
  Future<ActionResult<void>> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) return ActionResult.fail('Not logged in.');
    await user.sendEmailVerification();
    return ActionResult.ok('Verification email sent.');
  }

  @override
  Future<ActionResult<void>> verifyEmailDemoOnly() async {
    await _auth.currentUser?.reload();
    return ActionResult.ok('Verification status refreshed.');
  }

  @override
  Future<ActionResult<AppUser>> updateProfile({
    String? username,
    String? freeFireUid,
    String? phone,
    String? avatarPath,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return ActionResult.fail('Not logged in.');
    String? avatarUrl;
    if (avatarPath != null && avatarPath.isNotEmpty) {
      final ref = _storage.ref('avatars/$uid/profile.jpg');
      await ref.putFile(File(avatarPath));
      avatarUrl = await ref.getDownloadURL();
    }
    final updates = <String, dynamic>{};
    if (username != null && username.trim().isNotEmpty) updates['username'] = username.trim();
    if (freeFireUid != null && freeFireUid.trim().isNotEmpty) {
      updates['freeFireUid'] = freeFireUid.trim();
    }
    if (phone != null && phone.trim().isNotEmpty) updates['phone'] = phone.trim();
    if (avatarUrl != null) updates['avatarUrl'] = avatarUrl;

    await _db.collection('users').doc(uid).update(updates);
    final doc = await _db.collection('users').doc(uid).get();
    final updated = AppUser.fromMap({...(doc.data() ?? {}), 'uid': uid});
    _cachedUser = updated;
    return ActionResult.ok('Profile updated.', updated);
  }

  @override
  Future<ActionResult<void>> toggleFavoriteTournament(String tournamentId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return ActionResult.fail('Please log in.');
    final ref = _db.collection('users').doc(uid);
    final favs = _cachedUser?.favoriteTournamentIds ?? [];
    await ref.update({
      'favoriteTournamentIds': favs.contains(tournamentId)
          ? FieldValue.arrayRemove([tournamentId])
          : FieldValue.arrayUnion([tournamentId]),
    });
    return ActionResult.ok('Favorites updated.');
  }

  @override
  Stream<List<Tournament>> watchTournaments() {
    Query<Map<String, dynamic>> query = _db.collection('tournaments');
    if (_cachedUser?.isAdmin != true) {
      query = query.where('approvalStatus', isEqualTo: 'APPROVED');
    }
    return query
        .orderBy('startTime', descending: false)
        .snapshots()
        .map((snap) => snap.docs.map((d) => _tournamentFromDoc(d.id, d.data())).toList());
  }

  Tournament _tournamentFromDoc(String id, Map<String, dynamic> data) {
    return Tournament(
      id: id,
      title: data['title'] as String? ?? '',
      mode: GameMode.values.firstWhere(
        (e) => e.name == data['mode'],
        orElse: () => GameMode.freeFire,
      ),
      subMode: SubMode.values.firstWhere(
        (e) => e.name == data['subMode'],
        orElse: () => SubMode.squad,
      ),
      matchFormat: data['matchFormat'] as String? ?? '',
      description: data['description'] as String? ?? '',
      rules: data['rules'] as String? ?? '',
      startTime: (data['startTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      registrationCloseTime:
          (data['registrationCloseTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      prizePool: (data['prizePool'] as num?)?.toDouble() ?? 0,
      entryFee: (data['entryFee'] as num?)?.toDouble() ?? 0,
      feePerTeam: data['feePerTeam'] as bool? ?? false,
      maxParticipants: (data['maxParticipants'] as num?)?.toInt() ?? 0,
      joinedCount: (data['joinedCount'] as num?)?.toInt() ?? 0,
      teamSize: (data['teamSize'] as num?)?.toInt() ?? 1,
      status: TournamentStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => TournamentStatus.upcoming,
      ),
      approvalStatus: ApprovalStatus.values.firstWhere(
        (e) => e.code == data['approvalStatus'],
        orElse: () => ApprovalStatus.approved,
      ),
      isUserContest: data['isUserContest'] as bool? ?? false,
      isFeatured: data['isFeatured'] as bool? ?? false,
      organizerId: data['organizerId'] as String? ?? '',
      organizerName: data['organizerName'] as String? ?? '',
      bannerUrl: data['bannerUrl'] as String?,
      roomId: data['roomId'] as String?,
      roomPassword: data['roomPassword'] as String?,
      roomReleased: data['roomReleased'] as bool? ?? false,
      prizeDistribution: (data['prizeDistribution'] as List<dynamic>? ?? [])
          .map((e) => PrizeTier.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  @override
  Future<ActionResult<Tournament>> createUserContest(Tournament contest) async {
    try {
      final callable = _functions.httpsCallable('submitUserContest');
      final res = await callable.call({
        'title': contest.title,
        'mode': contest.mode.name,
        'subMode': contest.subMode.name,
        'matchFormat': contest.matchFormat,
        'description': contest.description,
        'rules': contest.rules,
        'startTime': contest.startTime.toUtc().toIso8601String(),
        'registrationCloseTime': contest.registrationCloseTime.toUtc().toIso8601String(),
        'prizePool': contest.prizePool,
        'entryFee': contest.entryFee,
        'feePerTeam': contest.feePerTeam,
        'maxParticipants': contest.maxParticipants,
        'teamSize': contest.teamSize,
      });
      return ActionResult.ok('Contest submitted for approval!', contest.copyWith());
    } on FirebaseFunctionsException catch (e) {
      return ActionResult.fail(e.message ?? 'Could not submit contest.');
    }
  }

  @override
  Stream<List<Registration>> watchUserRegistrations(String userId) {
    return _db
        .collection('registrations')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => _regFromDoc(d.id, d.data())).toList());
  }

  @override
  Stream<List<Registration>> watchTournamentRegistrations(String tournamentId) {
    return _db
        .collection('registrations')
        .where('tournamentId', isEqualTo: tournamentId)
        .snapshots()
        .map((snap) => snap.docs.map((d) => _regFromDoc(d.id, d.data())).toList());
  }

  Registration _regFromDoc(String id, Map<String, dynamic> d) => Registration(
        id: id,
        tournamentId: d['tournamentId'] as String? ?? '',
        tournamentTitle: d['tournamentTitle'] as String? ?? '',
        userId: d['userId'] as String? ?? '',
        playerName: d['playerName'] as String? ?? '',
        freeFireUid: d['freeFireUid'] as String? ?? '',
        teamName: d['teamName'] as String?,
        teamLeader: d['teamLeader'] as String?,
        teammateUids: List<String>.from(d['teammateUids'] ?? []),
        contactPhone: d['contactPhone'] as String?,
        amountPaid: (d['amountPaid'] as num?)?.toDouble() ?? 0,
        transactionId: d['transactionId'] as String?,
        status: RegistrationStatus.values.firstWhere(
          (e) => e.name == d['status'],
          orElse: () => RegistrationStatus.confirmed,
        ),
        createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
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
    try {
      final callable = _functions.httpsCallable('registerForTournament');
      final res = await callable.call({
        'tournamentId': tournamentId,
        'playerName': playerName,
        'freeFireUid': freeFireUid,
        'teamName': teamName,
        'teamLeader': teamLeader,
        'teammateUids': teammateUids,
        'contactPhone': contactPhone,
      });
      final regId = res.data['registrationId'] as String? ?? '';
      return ActionResult.ok(
        'Successfully entered tournament!',
        Registration(
          id: regId,
          tournamentId: tournamentId,
          tournamentTitle: '',
          userId: _auth.currentUser?.uid ?? '',
          playerName: playerName,
          freeFireUid: freeFireUid,
          teamName: teamName,
          teamLeader: teamLeader,
          teammateUids: teammateUids,
          contactPhone: contactPhone,
          amountPaid: 0,
          createdAt: DateTime.now(),
        ),
      );
    } on FirebaseFunctionsException catch (e) {
      return ActionResult.fail(e.message ?? 'Registration failed.');
    }
  }

  @override
  Future<ActionResult<void>> cancelRegistration(String registrationId) async {
    try {
      await _functions.httpsCallable('cancelRegistration').call({'registrationId': registrationId});
      return ActionResult.ok('Registration cancelled.');
    } on FirebaseFunctionsException catch (e) {
      return ActionResult.fail(e.message ?? 'Cancel failed.');
    }
  }

  @override
  Stream<List<Team>> watchUserTeams(String userId) {
    return _db
        .collection('teams')
        .where('ownerUid', isEqualTo: userId)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => Team(
                  id: d.id,
                  ownerUid: d['ownerUid'] as String? ?? '',
                  name: d['name'] as String? ?? '',
                  tag: d['tag'] as String? ?? '',
                  members: (d['members'] as List<dynamic>? ?? [])
                      .map((m) => TeamMember(
                            name: m['name'] ?? '',
                            freeFireUid: m['freeFireUid'] ?? '',
                            role: m['role'] ?? 'Player',
                          ))
                      .toList(),
                  createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
                ))
            .toList());
  }

  @override
  Future<ActionResult<Team>> saveTeam({
    String? existingId,
    required String name,
    required String tag,
    required List<TeamMember> members,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return ActionResult.fail('Not logged in.');
    final ref = existingId != null
        ? _db.collection('teams').doc(existingId)
        : _db.collection('teams').doc();
    await ref.set({
      'ownerUid': uid,
      'name': name.trim(),
      'tag': tag.trim().toUpperCase(),
      'members': members
          .map((m) => {'name': m.name, 'freeFireUid': m.freeFireUid, 'role': m.role})
          .toList(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    return ActionResult.ok(
      'Team saved.',
      Team(
        id: ref.id,
        ownerUid: uid,
        name: name,
        tag: tag,
        members: members,
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<ActionResult<void>> deleteTeam(String teamId) async {
    await _db.collection('teams').doc(teamId).delete();
    return ActionResult.ok('Team deleted.');
  }

  @override
  Stream<List<MatchModel>> watchMatches() {
    return _db.collection('matches').snapshots().map((snap) => snap.docs.map((d) {
          final data = d.data();
          return MatchModel(
            id: d.id,
            tournamentId: data['tournamentId'] ?? '',
            tournamentTitle: data['tournamentTitle'] ?? '',
            roundName: data['roundName'] ?? '',
            teamA: data['teamA'] ?? '',
            teamB: data['teamB'] ?? '',
            scoreA: (data['scoreA'] as num?)?.toInt() ?? 0,
            scoreB: (data['scoreB'] as num?)?.toInt() ?? 0,
            state: MatchState.values.firstWhere(
              (e) => e.name == data['state'],
              orElse: () => MatchState.upcoming,
            ),
            scheduledAt: (data['scheduledAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
            winnerName: data['winnerName'] as String?,
          );
        }).toList());
  }

  @override
  Stream<List<RecentWinner>> watchRecentWinners() {
    return _db
        .collection('results')
        .orderBy('createdAt', descending: true)
        .limit(10)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => RecentWinner(
                  id: d.id,
                  rank: (d['rank'] as num?)?.toInt() ?? 1,
                  playerName: d['playerName'] ?? '',
                  prizeWon: (d['prizeWon'] as num?)?.toDouble() ?? 0,
                  tournamentName: d['tournamentName'] ?? '',
                ))
            .toList());
  }

  @override
  Stream<WalletBalance> watchWalletBalance(String userId) {
    return _db.collection('wallet_balances').doc(userId).snapshots().map((doc) {
      final d = doc.data() ?? {};
      return WalletBalance(
        userId: userId,
        available: (d['available'] as num?)?.toDouble() ?? 0,
        pending: (d['pending'] as num?)?.toDouble() ?? 0,
        updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
    });
  }

  @override
  Stream<List<WalletTransaction>> watchTransactions(String userId) {
    return _db
        .collection('transactions')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) {
              final data = d.data();
              return WalletTransaction(
                id: d.id,
                userId: userId,
                type: TransactionType.values.firstWhere(
                  (e) => e.name == data['type'],
                  orElse: () => TransactionType.deposit,
                ),
                amount: (data['amount'] as num?)?.toDouble() ?? 0,
                status: TransactionStatus.values.firstWhere(
                  (e) => e.name == data['status'],
                  orElse: () => TransactionStatus.pending,
                ),
                description: data['description'] ?? '',
                referenceId: data['referenceId'],
                createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
              );
            }).toList());
  }

  @override
  Stream<List<PaymentRequest>> watchUserPaymentRequests(String userId) {
    return _db
        .collection('payment_requests')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => _paymentFromDoc(d.id, d.data())).toList());
  }

  PaymentRequest _paymentFromDoc(String id, Map<String, dynamic> d) => PaymentRequest(
        id: id,
        userId: d['userId'] ?? '',
        username: d['username'] ?? '',
        amount: (d['amount'] as num?)?.toDouble() ?? 0,
        provider: PaymentProvider.values.firstWhere(
          (e) => e.name == d['provider'],
          orElse: () => PaymentProvider.esewa,
        ),
        referenceCode: d['referenceCode'] ?? '',
        proofImagePath: d['proofImageUrl'],
        status: RequestStatus.values.firstWhere(
          (e) => e.name == d['status'],
          orElse: () => RequestStatus.pending,
        ),
        adminNote: d['adminNote'],
        createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );

  @override
  Stream<List<WithdrawalRequest>> watchUserWithdrawals(String userId) {
    return _db
        .collection('withdrawal_requests')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => _withdrawalFromDoc(d.id, d.data())).toList());
  }

  WithdrawalRequest _withdrawalFromDoc(String id, Map<String, dynamic> d) => WithdrawalRequest(
        id: id,
        userId: d['userId'] ?? '',
        username: d['username'] ?? '',
        amount: (d['amount'] as num?)?.toDouble() ?? 0,
        provider: PaymentProvider.values.firstWhere(
          (e) => e.name == d['provider'],
          orElse: () => PaymentProvider.esewa,
        ),
        accountNumber: d['accountNumber'] ?? '',
        accountHolderName: d['accountHolderName'] ?? '',
        status: RequestStatus.values.firstWhere(
          (e) => e.name == d['status'],
          orElse: () => RequestStatus.pending,
        ),
        adminNote: d['adminNote'],
        createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );

  @override
  Future<ActionResult<PaymentRequest>> submitDepositRequest({
    required double amount,
    required PaymentProvider provider,
    required String referenceCode,
    String? proofImagePath,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return ActionResult.fail('Please log in.');
    String? proofUrl;
    if (proofImagePath != null && proofImagePath.isNotEmpty) {
      final ref = _storage.ref('payment_proofs/$uid/${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(File(proofImagePath));
      proofUrl = await ref.getDownloadURL();
    }
    final res = await _functions.httpsCallable('submitDepositRequest').call({
      'amount': amount,
      'provider': provider.name,
      'referenceCode': referenceCode.trim(),
      'proofImageUrl': proofUrl,
    });
    return ActionResult.ok(
      'Deposit submitted for admin verification.',
      PaymentRequest(
        id: res.data['requestId'] ?? '',
        userId: uid,
        username: _cachedUser?.username ?? '',
        amount: amount,
        provider: provider,
        referenceCode: referenceCode,
        proofImagePath: proofUrl,
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<ActionResult<WithdrawalRequest>> submitWithdrawalRequest({
    required double amount,
    required PaymentProvider provider,
    required String accountNumber,
    required String accountHolderName,
  }) async {
    try {
      final res = await _functions.httpsCallable('submitWithdrawalRequest').call({
        'amount': amount,
        'provider': provider.name,
        'accountNumber': accountNumber.trim(),
        'accountHolderName': accountHolderName.trim(),
      });
      return ActionResult.ok(
        'Withdrawal request submitted.',
        WithdrawalRequest(
          id: res.data['requestId'] ?? '',
          userId: _auth.currentUser?.uid ?? '',
          username: _cachedUser?.username ?? '',
          amount: amount,
          provider: provider,
          accountNumber: accountNumber,
          accountHolderName: accountHolderName,
          createdAt: DateTime.now(),
        ),
      );
    } on FirebaseFunctionsException catch (e) {
      return ActionResult.fail(e.message ?? 'Withdrawal request failed.');
    }
  }

  @override
  Stream<List<AppNotification>> watchNotifications(String userId) {
    return _db
        .collection('notifications')
        .where('userId', whereIn: [userId, 'ALL'])
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => AppNotification(
                  id: d.id,
                  userId: d['userId'] ?? userId,
                  title: d['title'] ?? '',
                  body: d['body'] ?? '',
                  category: NotificationCategory.values.firstWhere(
                    (e) => e.name == d['category'],
                    orElse: () => NotificationCategory.announcement,
                  ),
                  isRead: d['isRead'] as bool? ?? false,
                  createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
                ))
            .toList());
  }

  @override
  Future<void> markNotificationRead(String notificationId) =>
      _db.collection('notifications').doc(notificationId).update({'isRead': true});

  @override
  Future<void> markAllNotificationsRead(String userId) async {
    final snap = await _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  @override
  Stream<List<Announcement>> watchAnnouncements() {
    return _db
        .collection('announcements')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => Announcement(
                  id: d.id,
                  title: d['title'] ?? '',
                  message: d['message'] ?? '',
                  isPinned: d['isPinned'] as bool? ?? false,
                  createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
                ))
            .toList());
  }

  @override
  Stream<AdminSettings> watchAdminSettings() {
    return _db.collection('admin_settings').doc('global').snapshots().map((doc) {
      final d = doc.data() ?? {};
      return AdminSettings(
        esewaId: d['esewaId'] ?? const AdminSettings().esewaId,
        khaltiId: d['khaltiId'] ?? const AdminSettings().khaltiId,
        paymentInstructions:
            d['paymentInstructions'] ?? const AdminSettings().paymentInstructions,
        customCsFormatsEnabled: d['customCsFormatsEnabled'] as bool? ?? true,
        referralEnabled: d['referralEnabled'] as bool? ?? true,
        referralBonusNpr: (d['referralBonusNpr'] as num?)?.toDouble() ?? 25,
      );
    });
  }

  // ---------------- ADMIN ----------------

  @override
  Stream<List<AppUser>> watchAllUsers() => _db
      .collection('users')
      .snapshots()
      .map((s) => s.docs.map((d) => AppUser.fromMap({...d.data(), 'uid': d.id})).toList());

  @override
  Stream<List<PaymentRequest>> watchAllPaymentRequests() => _db
      .collection('payment_requests')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => _paymentFromDoc(d.id, d.data())).toList());

  @override
  Stream<List<WithdrawalRequest>> watchAllWithdrawalRequests() => _db
      .collection('withdrawal_requests')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => _withdrawalFromDoc(d.id, d.data())).toList());

  @override
  Future<ActionResult<Tournament>> adminSaveTournament(Tournament tournament) async {
    await _functions.httpsCallable('adminSaveTournament').call({
      'id': tournament.id,
      'title': tournament.title,
      'mode': tournament.mode.name,
      'subMode': tournament.subMode.name,
      'matchFormat': tournament.matchFormat,
      'description': tournament.description,
      'rules': tournament.rules,
      'startTime': tournament.startTime.toUtc().toIso8601String(),
      'registrationCloseTime': tournament.registrationCloseTime.toUtc().toIso8601String(),
      'prizePool': tournament.prizePool,
      'entryFee': tournament.entryFee,
      'maxParticipants': tournament.maxParticipants,
      'teamSize': tournament.teamSize,
      'status': tournament.status.name,
    });
    return ActionResult.ok('Tournament saved.', tournament);
  }

  @override
  Future<ActionResult<void>> adminDeleteTournament(String tournamentId) async {
    await _functions.httpsCallable('adminDeleteTournament').call({'tournamentId': tournamentId});
    return ActionResult.ok('Tournament deleted.');
  }

  @override
  Future<ActionResult<void>> adminReleaseRoom({
    required String tournamentId,
    required String roomId,
    required String roomPassword,
  }) async {
    await _functions.httpsCallable('adminReleaseRoom').call({
      'tournamentId': tournamentId,
      'roomId': roomId,
      'roomPassword': roomPassword,
    });
    return ActionResult.ok('Room credentials released.');
  }

  @override
  Future<ActionResult<void>> adminReviewContest({
    required String tournamentId,
    required bool approve,
    String? reason,
  }) async {
    await _functions.httpsCallable('adminReviewContest').call({
      'tournamentId': tournamentId,
      'approve': approve,
      'reason': reason,
    });
    return ActionResult.ok(approve ? 'Approved.' : 'Rejected.');
  }

  @override
  Future<ActionResult<void>> adminReviewPayment({
    required String requestId,
    required bool approve,
    String? note,
  }) async {
    await _functions.httpsCallable('adminReviewPayment').call({
      'requestId': requestId,
      'approve': approve,
      'note': note,
    });
    return ActionResult.ok(approve ? 'Payment approved.' : 'Payment rejected.');
  }

  @override
  Future<ActionResult<void>> adminReviewWithdrawal({
    required String requestId,
    required bool approve,
    String? note,
  }) async {
    await _functions.httpsCallable('adminReviewWithdrawal').call({
      'requestId': requestId,
      'approve': approve,
      'note': note,
    });
    return ActionResult.ok(approve ? 'Withdrawal approved.' : 'Withdrawal rejected.');
  }

  @override
  Future<ActionResult<void>> adminUpdateMatchResult(MatchModel match) async {
    await _functions.httpsCallable('adminUpdateMatchResult').call({
      'matchId': match.id,
      'tournamentId': match.tournamentId,
      'scoreA': match.scoreA,
      'scoreB': match.scoreB,
      'state': match.state.name,
      'winnerName': match.winnerName,
    });
    return ActionResult.ok('Match updated.');
  }

  @override
  Future<ActionResult<void>> adminDistributePrizes(String matchId) async {
    await _functions.httpsCallable('adminDistributePrizes').call({'matchId': matchId});
    return ActionResult.ok('Prizes distributed.');
  }

  @override
  Future<ActionResult<void>> adminToggleUserBan({
    required String userId,
    required bool ban,
    String? reason,
  }) async {
    await _functions.httpsCallable('adminToggleUserBan').call({
      'userId': userId,
      'ban': ban,
      'reason': reason,
    });
    return ActionResult.ok(ban ? 'User banned.' : 'User unbanned.');
  }

  @override
  Future<ActionResult<void>> adminPublishAnnouncement({
    required String title,
    required String message,
    bool pinned = false,
  }) async {
    await _db.collection('announcements').add({
      'title': title,
      'message': message,
      'isPinned': pinned,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ActionResult.ok('Announcement published.');
  }

  @override
  Future<ActionResult<void>> adminSendBroadcastNotification({
    required String title,
    required String body,
  }) async {
    await _functions.httpsCallable('adminBroadcastNotification').call({
      'title': title,
      'body': body,
    });
    return ActionResult.ok('Broadcast sent.');
  }

  @override
  Future<ActionResult<void>> adminUpdateSettings(AdminSettings settings) async {
    await _db.collection('admin_settings').doc('global').set({
      'esewaId': settings.esewaId,
      'khaltiId': settings.khaltiId,
      'paymentInstructions': settings.paymentInstructions,
      'customCsFormatsEnabled': settings.customCsFormatsEnabled,
      'referralEnabled': settings.referralEnabled,
      'referralBonusNpr': settings.referralBonusNpr,
    }, SetOptions(merge: true));
    return ActionResult.ok('Settings saved.');
  }

  @override
  Future<ActionResult<void>> adminUpdateRegistrationStatus({
    required String registrationId,
    required RegistrationStatus status,
  }) async {
    await _db.collection('registrations').doc(registrationId).update({'status': status.name});
    return ActionResult.ok('Registration updated.');
  }
}
