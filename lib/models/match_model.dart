enum MatchState {
  upcoming('UPCOMING'),
  live('LIVE'),
  completed('COMPLETED');

  final String label;
  const MatchState(this.label);
}

class MatchStanding {
  final int rank;
  final String participantName;
  final String? freeFireUid;
  final int kills;
  final int points;
  final double prizeWon;
  final bool prizeDistributed;

  const MatchStanding({
    required this.rank,
    required this.participantName,
    this.freeFireUid,
    this.kills = 0,
    this.points = 0,
    this.prizeWon = 0,
    this.prizeDistributed = false,
  });
}

class MatchModel {
  final String id;
  final String tournamentId;
  final String tournamentTitle;
  final String roundName;
  final String teamA;
  final String teamB;
  final int scoreA;
  final int scoreB;
  final MatchState state;
  final DateTime scheduledAt;
  final String? winnerName;
  final String? streamOrWatchNote;
  final List<MatchStanding> standings;

  const MatchModel({
    required this.id,
    required this.tournamentId,
    required this.tournamentTitle,
    required this.roundName,
    required this.teamA,
    required this.teamB,
    this.scoreA = 0,
    this.scoreB = 0,
    required this.state,
    required this.scheduledAt,
    this.winnerName,
    this.streamOrWatchNote,
    this.standings = const [],
  });

  MatchModel copyWith({
    int? scoreA,
    int? scoreB,
    MatchState? state,
    String? winnerName,
    List<MatchStanding>? standings,
  }) =>
      MatchModel(
        id: id,
        tournamentId: tournamentId,
        tournamentTitle: tournamentTitle,
        roundName: roundName,
        teamA: teamA,
        teamB: teamB,
        scoreA: scoreA ?? this.scoreA,
        scoreB: scoreB ?? this.scoreB,
        state: state ?? this.state,
        scheduledAt: scheduledAt,
        winnerName: winnerName ?? this.winnerName,
        streamOrWatchNote: streamOrWatchNote,
        standings: standings ?? this.standings,
      );
}
