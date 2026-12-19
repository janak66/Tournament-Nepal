import '../models/admin_settings.dart';
import '../models/app_user.dart';
import '../models/match_model.dart';
import '../models/notification_models.dart';
import '../models/payment_models.dart';
import '../models/registration.dart';
import '../models/team.dart';
import '../models/tournament.dart';
import '../models/wallet_models.dart';

class ActionResult<T> {
  final bool success;
  final String message;
  final T? data;

  const ActionResult({
    required this.success,
    required this.message,
    this.data,
  });

  factory ActionResult.ok(String message, [T? data]) =>
      ActionResult(success: true, message: message, data: data);

  factory ActionResult.fail(String message) =>
      ActionResult(success: false, message: message);
}

abstract class AppRepository {
  // Auth & Profile
  Stream<AppUser?> watchCurrentUser();
  AppUser? get currentUser;
  Future<ActionResult<AppUser>> login({
    required String email,
    required String password,
  });
  Future<ActionResult<AppUser>> register({
    required String username,
    required String email,
    required String password,
    String? freeFireUid,
    String? referralCode,
  });
  Future<ActionResult<void>> logout();
  Future<ActionResult<void>> sendPasswordReset(String email);
  Future<ActionResult<void>> sendEmailVerification();
  Future<ActionResult<void>> verifyEmailDemoOnly();
  Future<ActionResult<AppUser>> updateProfile({
    String? username,
    String? freeFireUid,
    String? phone,
    String? avatarPath,
  });
  Future<ActionResult<void>> toggleFavoriteTournament(String tournamentId);

  // Tournaments & Contests
  Stream<List<Tournament>> watchTournaments();
  Future<ActionResult<Tournament>> createUserContest(Tournament contest);
  Future<ActionResult<void>> cancelRegistration(String registrationId);

  // Registration
  Stream<List<Registration>> watchUserRegistrations(String userId);
  Stream<List<Registration>> watchTournamentRegistrations(String tournamentId);
  Future<ActionResult<Registration>> registerForTournament({
    required String tournamentId,
    required String playerName,
    required String freeFireUid,
    String? teamName,
    String? teamLeader,
    List<String> teammateUids = const [],
    String? contactPhone,
  });

  // Teams
  Stream<List<Team>> watchUserTeams(String userId);
  Future<ActionResult<Team>> saveTeam({
    String? existingId,
    required String name,
    required String tag,
    required List<TeamMember> members,
  });
  Future<ActionResult<void>> deleteTeam(String teamId);

  // Matches & Results
  Stream<List<MatchModel>> watchMatches();
  Stream<List<RecentWinner>> watchRecentWinners();

  // Wallet & Payments
  Stream<WalletBalance> watchWalletBalance(String userId);
  Stream<List<WalletTransaction>> watchTransactions(String userId);
  Stream<List<PaymentRequest>> watchUserPaymentRequests(String userId);
  Stream<List<WithdrawalRequest>> watchUserWithdrawals(String userId);
  Future<ActionResult<PaymentRequest>> submitDepositRequest({
    required double amount,
    required PaymentProvider provider,
    required String referenceCode,
    String? proofImagePath,
  });
  Future<ActionResult<WithdrawalRequest>> submitWithdrawalRequest({
    required double amount,
    required PaymentProvider provider,
    required String accountNumber,
    required String accountHolderName,
  });

  // Notifications & Announcements
  Stream<List<AppNotification>> watchNotifications(String userId);
  Future<void> markNotificationRead(String notificationId);
  Future<void> markAllNotificationsRead(String userId);
  Stream<List<Announcement>> watchAnnouncements();
  Stream<AdminSettings> watchAdminSettings();

  // Admin Operations (protected by role check & server-side rules/functions)
  Stream<List<AppUser>> watchAllUsers();
  Stream<List<PaymentRequest>> watchAllPaymentRequests();
  Stream<List<WithdrawalRequest>> watchAllWithdrawalRequests();
  Future<ActionResult<Tournament>> adminSaveTournament(Tournament tournament);
  Future<ActionResult<void>> adminDeleteTournament(String tournamentId);
  Future<ActionResult<void>> adminReleaseRoom({
    required String tournamentId,
    required String roomId,
    required String roomPassword,
  });
  Future<ActionResult<void>> adminReviewContest({
    required String tournamentId,
    required bool approve,
    String? reason,
  });
  Future<ActionResult<void>> adminReviewPayment({
    required String requestId,
    required bool approve,
    String? note,
  });
  Future<ActionResult<void>> adminReviewWithdrawal({
    required String requestId,
    required bool approve,
    String? note,
  });
  Future<ActionResult<void>> adminUpdateMatchResult(MatchModel match);
  Future<ActionResult<void>> adminDistributePrizes(String matchId);
  Future<ActionResult<void>> adminToggleUserBan({
    required String userId,
    required bool ban,
    String? reason,
  });
  Future<ActionResult<void>> adminPublishAnnouncement({
    required String title,
    required String message,
    bool pinned = false,
  });
  Future<ActionResult<void>> adminSendBroadcastNotification({
    required String title,
    required String body,
  });
  Future<ActionResult<void>> adminUpdateSettings(AdminSettings settings);
  Future<ActionResult<void>> adminUpdateRegistrationStatus({
    required String registrationId,
    required RegistrationStatus status,
  });
}
