enum GameMode {
  freeFire('Free Fire', 'BR-Ranked'),
  loneWolf('Lone Wolf', 'Lone Wolf'),
  clashSquad('Clash Squad', 'Clash Squad');

  final String label;
  final String shortLabel;
  const GameMode(this.label, this.shortLabel);
}

enum SubMode {
  solo('Solo', 1),
  duo('Duo', 2),
  squad('Squad', 4),
  oneVsOne('1v1', 1),
  twoVsTwo('2v2', 2),
  fourVsFour('4v4', 4),
  custom('Custom', 4);

  final String label;
  final int defaultTeamSize;
  const SubMode(this.label, this.defaultTeamSize);
}

enum TournamentStatus {
  upcoming('UPCOMING'),
  liveSoon('LIVE SOON'),
  ongoing('ONGOING'),
  completed('COMPLETED'),
  cancelled('CANCELLED');

  final String label;
  const TournamentStatus(this.label);
}

enum ApprovalStatus {
  pendingApproval('PENDING_APPROVAL'),
  approved('APPROVED'),
  rejected('REJECTED');

  final String code;
  const ApprovalStatus(this.code);
}

class PrizeTier {
  final String rank;
  final double amount;
  final String? note;

  const PrizeTier({required this.rank, required this.amount, this.note});

  Map<String, dynamic> toMap() => {'rank': rank, 'amount': amount, 'note': note};

  factory PrizeTier.fromMap(Map<String, dynamic> map) => PrizeTier(
        rank: map['rank'] as String? ?? '1st',
        amount: (map['amount'] as num?)?.toDouble() ?? 0,
        note: map['note'] as String?,
      );
}

class Tournament {
  final String id;
  final String title;
  final GameMode mode;
  final SubMode subMode;
  final String matchFormat;
  final String description;
  final String rules;
  final DateTime startTime;
  final DateTime registrationCloseTime;
  final double prizePool;
  final double entryFee;
  final bool feePerTeam;
  final int maxParticipants;
  final int joinedCount;
  final int teamSize;
  final TournamentStatus status;
  final ApprovalStatus approvalStatus;
  final bool isUserContest;
  final bool isFeatured;
  final String organizerId;
  final String organizerName;
  final String? bannerUrl;
  final List<PrizeTier> prizeDistribution;
  final String? roomId;
  final String? roomPassword;
  final bool roomReleased;
  final DateTime createdAt;

  const Tournament({
    required this.id,
    required this.title,
    required this.mode,
    required this.subMode,
    required this.matchFormat,
    required this.description,
    required this.rules,
    required this.startTime,
    required this.registrationCloseTime,
    required this.prizePool,
    required this.entryFee,
    this.feePerTeam = false,
    required this.maxParticipants,
    this.joinedCount = 0,
    required this.teamSize,
    required this.status,
    this.approvalStatus = ApprovalStatus.approved,
    this.isUserContest = false,
    this.isFeatured = false,
    required this.organizerId,
    required this.organizerName,
    this.bannerUrl,
    this.prizeDistribution = const [],
    this.roomId,
    this.roomPassword,
    this.roomReleased = false,
    required this.createdAt,
  });

  int get availableSlots => (maxParticipants - joinedCount).clamp(0, maxParticipants);
  bool get isFull => availableSlots <= 0;
  bool get isRegistrationOpen =>
      approvalStatus == ApprovalStatus.approved &&
      (status == TournamentStatus.upcoming || status == TournamentStatus.liveSoon) &&
      !isFull &&
      DateTime.now().isBefore(registrationCloseTime);

  Tournament copyWith({
    String? title,
    GameMode? mode,
    SubMode? subMode,
    String? matchFormat,
    String? description,
    String? rules,
    DateTime? startTime,
    DateTime? registrationCloseTime,
    double? prizePool,
    double? entryFee,
    bool? feePerTeam,
    int? maxParticipants,
    int? joinedCount,
    int? teamSize,
    TournamentStatus? status,
    ApprovalStatus? approvalStatus,
    bool? isFeatured,
    String? bannerUrl,
    List<PrizeTier>? prizeDistribution,
    String? roomId,
    String? roomPassword,
    bool? roomReleased,
  }) {
    return Tournament(
      id: id,
      title: title ?? this.title,
      mode: mode ?? this.mode,
      subMode: subMode ?? this.subMode,
      matchFormat: matchFormat ?? this.matchFormat,
      description: description ?? this.description,
      rules: rules ?? this.rules,
      startTime: startTime ?? this.startTime,
      registrationCloseTime: registrationCloseTime ?? this.registrationCloseTime,
      prizePool: prizePool ?? this.prizePool,
      entryFee: entryFee ?? this.entryFee,
      feePerTeam: feePerTeam ?? this.feePerTeam,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      joinedCount: joinedCount ?? this.joinedCount,
      teamSize: teamSize ?? this.teamSize,
      status: status ?? this.status,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      isUserContest: isUserContest,
      isFeatured: isFeatured ?? this.isFeatured,
      organizerId: organizerId,
      organizerName: organizerName,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      prizeDistribution: prizeDistribution ?? this.prizeDistribution,
      roomId: roomId ?? this.roomId,
      roomPassword: roomPassword ?? this.roomPassword,
      roomReleased: roomReleased ?? this.roomReleased,
      createdAt: createdAt,
    );
  }
}
