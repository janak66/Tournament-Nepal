class TeamMember {
  final String name;
  final String freeFireUid;
  final String role; // Leader, Rusher, Sniper, Support

  const TeamMember({
    required this.name,
    required this.freeFireUid,
    this.role = 'Player',
  });
}

class Team {
  final String id;
  final String ownerUid;
  final String name;
  final String tag;
  final List<TeamMember> members;
  final DateTime createdAt;

  const Team({
    required this.id,
    required this.ownerUid,
    required this.name,
    required this.tag,
    required this.members,
    required this.createdAt,
  });
}
