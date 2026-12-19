import 'package:flutter_test/flutter_test.dart';
import 'package:tournament_nepal/models/payment_models.dart';
import 'package:tournament_nepal/models/tournament.dart';
import 'package:tournament_nepal/repositories/demo_repository.dart';

void main() {
  group('DemoRepository Business Rules', () {
    test('Player can login, enter tournament, and duplicate entry is blocked', () async {
      final repo = DemoRepository();
      final login = await repo.login(
        email: 'shadow@tournamentnepal.com',
        password: 'Demo@123',
      );
      expect(login.success, true);

      final reg1 = await repo.registerForTournament(
        tournamentId: 't_lw_1v1',
        playerName: 'ShadowGaming',
        freeFireUid: '2847591023',
      );
      expect(reg1.success, true);

      // Duplicate registration must fail
      final reg2 = await repo.registerForTournament(
        tournamentId: 't_lw_1v1',
        playerName: 'ShadowGaming',
        freeFireUid: '2847591023',
      );
      expect(reg2.success, false);
    });

    test('Manual deposit stays pending until admin approves', () async {
      final repo = DemoRepository();
      await repo.login(
        email: 'shadow@tournamentnepal.com',
        password: 'Demo@123',
      );
      final dep = await repo.submitDepositRequest(
        amount: 300,
        provider: PaymentProvider.esewa,
        referenceCode: 'ESW-TEST-1',
      );
      expect(dep.success, true);
      expect(dep.data?.status, RequestStatus.pending);
    });

    test('User contest is created as PENDING_APPROVAL and admin can approve', () async {
      final repo = DemoRepository();
      await repo.login(
        email: 'shadow@tournamentnepal.com',
        password: 'Demo@123',
      );
      final created = await repo.createUserContest(
        Tournament(
          id: 'draft',
          title: 'Test 1v1',
          mode: GameMode.loneWolf,
          subMode: SubMode.oneVsOne,
          matchFormat: '1v1',
          description: 'Test',
          rules: 'Fair play',
          startTime: DateTime.now().add(const Duration(days: 1)),
          registrationCloseTime: DateTime.now().add(const Duration(hours: 20)),
          prizePool: 500,
          entryFee: 20,
          maxParticipants: 8,
          teamSize: 1,
          status: TournamentStatus.upcoming,
          organizerId: 'user_shadow',
          organizerName: 'ShadowGaming',
          createdAt: DateTime.now(),
        ),
      );
      expect(created.success, true);
      expect(created.data?.approvalStatus, ApprovalStatus.pendingApproval);

      await repo.login(
        email: 'admin@tournamentnepal.com',
        password: 'Admin@123',
      );
      final approved = await repo.adminReviewContest(
        tournamentId: created.data!.id,
        approve: true,
      );
      expect(approved.success, true);
    });
  });
}
