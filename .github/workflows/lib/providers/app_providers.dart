import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_config.dart';
import '../models/admin_settings.dart';
import '../models/app_user.dart';
import '../models/match_model.dart';
import '../models/notification_models.dart';
import '../models/payment_models.dart';
import '../models/registration.dart';
import '../models/team.dart';
import '../models/tournament.dart';
import '../models/wallet_models.dart';
import '../repositories/app_repository.dart';
import '../repositories/demo_repository.dart';
import '../repositories/firebase_repository.dart';

final appRepositoryProvider = Provider<AppRepository>((ref) {
  if (AppConfig.isDemoMode) {
    return DemoRepository();
  }
  return FirebaseRepository();
});

final currentUserProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(appRepositoryProvider).watchCurrentUser();
});

final tournamentsProvider = StreamProvider<List<Tournament>>((ref) {
  return ref.watch(appRepositoryProvider).watchTournaments();
});

final approvedTournamentsProvider = Provider<List<Tournament>>((ref) {
  final all = ref.watch(tournamentsProvider).valueOrNull ?? [];
  return all.where((t) => t.approvalStatus == ApprovalStatus.approved).toList();
});

final matchesProvider = StreamProvider<List<MatchModel>>((ref) {
  return ref.watch(appRepositoryProvider).watchMatches();
});

final recentWinnersProvider = StreamProvider<List<RecentWinner>>((ref) {
  return ref.watch(appRepositoryProvider).watchRecentWinners();
});

final announcementsProvider = StreamProvider<List<Announcement>>((ref) {
  return ref.watch(appRepositoryProvider).watchAnnouncements();
});

final adminSettingsProvider = StreamProvider<AdminSettings>((ref) {
  return ref.watch(appRepositoryProvider).watchAdminSettings();
});

final userRegistrationsProvider = StreamProvider<List<Registration>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return Stream.value([]);
  return ref.watch(appRepositoryProvider).watchUserRegistrations(user.uid);
});

final userTeamsProvider = StreamProvider<List<Team>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return Stream.value([]);
  return ref.watch(appRepositoryProvider).watchUserTeams(user.uid);
});

final walletBalanceProvider = StreamProvider<WalletBalance>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) {
    return Stream.value(
      WalletBalance(userId: '', available: 0, pending: 0, updatedAt: DateTime.now()),
    );
  }
  return ref.watch(appRepositoryProvider).watchWalletBalance(user.uid);
});

final transactionsProvider = StreamProvider<List<WalletTransaction>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return Stream.value([]);
  return ref.watch(appRepositoryProvider).watchTransactions(user.uid);
});

final userPaymentRequestsProvider = StreamProvider<List<PaymentRequest>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return Stream.value([]);
  return ref.watch(appRepositoryProvider).watchUserPaymentRequests(user.uid);
});

final userWithdrawalsProvider = StreamProvider<List<WithdrawalRequest>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return Stream.value([]);
  return ref.watch(appRepositoryProvider).watchUserWithdrawals(user.uid);
});

final notificationsProvider = StreamProvider<List<AppNotification>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return Stream.value([]);
  return ref.watch(appRepositoryProvider).watchNotifications(user.uid);
});

final unreadNotificationCountProvider = Provider<int>((ref) {
  final list = ref.watch(notificationsProvider).valueOrNull ?? [];
  return list.where((n) => !n.isRead).length;
});

// Admin Providers
final allUsersProvider = StreamProvider<List<AppUser>>((ref) {
  return ref.watch(appRepositoryProvider).watchAllUsers();
});

final allPaymentRequestsProvider = StreamProvider<List<PaymentRequest>>((ref) {
  return ref.watch(appRepositoryProvider).watchAllPaymentRequests();
});

final allWithdrawalsProvider = StreamProvider<List<WithdrawalRequest>>((ref) {
  return ref.watch(appRepositoryProvider).watchAllWithdrawalRequests();
});

final tournamentRegistrationsProvider =
    StreamProvider.family<List<Registration>, String>((ref, tournamentId) {
  return ref.watch(appRepositoryProvider).watchTournamentRegistrations(tournamentId);
});
