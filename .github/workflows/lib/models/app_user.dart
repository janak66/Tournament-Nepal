class AppUser {
  final String uid;
  final String tnId;
  final String username;
  final String email;
  final String? freeFireUid;
  final String? phone;
  final String? avatarUrl;
  final bool emailVerified;
  final bool isAdmin;
  final bool isBanned;
  final String? banReason;
  final int tournamentsJoined;
  final int totalWins;
  final double totalEarnings;
  final int createdContestsCount;
  final String referralCode;
  final String? referredBy;
  final List<String> favoriteTournamentIds;
  final DateTime createdAt;

  const AppUser({
    required this.uid,
    required this.tnId,
    required this.username,
    required this.email,
    this.freeFireUid,
    this.phone,
    this.avatarUrl,
    this.emailVerified = false,
    this.isAdmin = false,
    this.isBanned = false,
    this.banReason,
    this.tournamentsJoined = 0,
    this.totalWins = 0,
    this.totalEarnings = 0,
    this.createdContestsCount = 0,
    this.referralCode = '',
    this.referredBy,
    this.favoriteTournamentIds = const [],
    required this.createdAt,
  });

  AppUser copyWith({
    String? username,
    String? freeFireUid,
    String? phone,
    String? avatarUrl,
    bool? emailVerified,
    bool? isAdmin,
    bool? isBanned,
    String? banReason,
    int? tournamentsJoined,
    int? totalWins,
    double? totalEarnings,
    int? createdContestsCount,
    List<String>? favoriteTournamentIds,
  }) {
    return AppUser(
      uid: uid,
      tnId: tnId,
      username: username ?? this.username,
      email: email,
      freeFireUid: freeFireUid ?? this.freeFireUid,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      emailVerified: emailVerified ?? this.emailVerified,
      isAdmin: isAdmin ?? this.isAdmin,
      isBanned: isBanned ?? this.isBanned,
      banReason: banReason ?? this.banReason,
      tournamentsJoined: tournamentsJoined ?? this.tournamentsJoined,
      totalWins: totalWins ?? this.totalWins,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      createdContestsCount: createdContestsCount ?? this.createdContestsCount,
      referralCode: referralCode,
      referredBy: referredBy,
      favoriteTournamentIds: favoriteTournamentIds ?? this.favoriteTournamentIds,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'tnId': tnId,
        'username': username,
        'email': email,
        'freeFireUid': freeFireUid,
        'phone': phone,
        'avatarUrl': avatarUrl,
        'emailVerified': emailVerified,
        'isBanned': isBanned,
        'banReason': banReason,
        'tournamentsJoined': tournamentsJoined,
        'totalWins': totalWins,
        'totalEarnings': totalEarnings,
        'createdContestsCount': createdContestsCount,
        'referralCode': referralCode,
        'referredBy': referredBy,
        'favoriteTournamentIds': favoriteTournamentIds,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppUser.fromMap(Map<String, dynamic> map, {bool isAdminClaim = false}) {
    return AppUser(
      uid: map['uid'] as String? ?? '',
      tnId: map['tnId'] as String? ?? 'TN00000',
      username: map['username'] as String? ?? 'Player',
      email: map['email'] as String? ?? '',
      freeFireUid: map['freeFireUid'] as String?,
      phone: map['phone'] as String?,
      avatarUrl: map['avatarUrl'] as String?,
      emailVerified: map['emailVerified'] as bool? ?? false,
      isAdmin: isAdminClaim || (map['isAdmin'] as bool? ?? false),
      isBanned: map['isBanned'] as bool? ?? false,
      banReason: map['banReason'] as String?,
      tournamentsJoined: (map['tournamentsJoined'] as num?)?.toInt() ?? 0,
      totalWins: (map['totalWins'] as num?)?.toInt() ?? 0,
      totalEarnings: (map['totalEarnings'] as num?)?.toDouble() ?? 0,
      createdContestsCount: (map['createdContestsCount'] as num?)?.toInt() ?? 0,
      referralCode: map['referralCode'] as String? ?? '',
      referredBy: map['referredBy'] as String?,
      favoriteTournamentIds: List<String>.from(map['favoriteTournamentIds'] ?? []),
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
