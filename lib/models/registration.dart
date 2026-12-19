enum RegistrationStatus {
  pending('Pending'),
  confirmed('Confirmed'),
  rejected('Rejected'),
  cancelled('Cancelled');

  final String label;
  const RegistrationStatus(this.label);
}

class Registration {
  final String id;
  final String tournamentId;
  final String tournamentTitle;
  final String userId;
  final String playerName;
  final String freeFireUid;
  final String? teamName;
  final String? teamLeader;
  final List<String> teammateUids;
  final String? contactPhone;
  final double amountPaid;
  final String? transactionId;
  final RegistrationStatus status;
  final DateTime createdAt;

  const Registration({
    required this.id,
    required this.tournamentId,
    required this.tournamentTitle,
    required this.userId,
    required this.playerName,
    required this.freeFireUid,
    this.teamName,
    this.teamLeader,
    this.teammateUids = const [],
    this.contactPhone,
    required this.amountPaid,
    this.transactionId,
    this.status = RegistrationStatus.confirmed,
    required this.createdAt,
  });

  Registration copyWith({RegistrationStatus? status}) => Registration(
        id: id,
        tournamentId: tournamentId,
        tournamentTitle: tournamentTitle,
        userId: userId,
        playerName: playerName,
        freeFireUid: freeFireUid,
        teamName: teamName,
        teamLeader: teamLeader,
        teammateUids: teammateUids,
        contactPhone: contactPhone,
        amountPaid: amountPaid,
        transactionId: transactionId,
        status: status ?? this.status,
        createdAt: createdAt,
      );
}
