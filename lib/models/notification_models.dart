enum NotificationCategory {
  registration,
  payment,
  roomRelease,
  matchUpdate,
  result,
  contestApproval,
  announcement,
}

class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String body;
  final NotificationCategory category;
  final bool isRead;
  final String? targetRoute;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.category,
    this.isRead = false,
    this.targetRoute,
    required this.createdAt,
  });

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        userId: userId,
        title: title,
        body: body,
        category: category,
        isRead: isRead ?? this.isRead,
        targetRoute: targetRoute,
        createdAt: createdAt,
      );
}

class Announcement {
  final String id;
  final String title;
  final String message;
  final bool isPinned;
  final DateTime createdAt;

  const Announcement({
    required this.id,
    required this.title,
    required this.message,
    this.isPinned = false,
    required this.createdAt,
  });
}

class RecentWinner {
  final String id;
  final int rank;
  final String playerName;
  final double prizeWon;
  final String tournamentName;

  const RecentWinner({
    required this.id,
    required this.rank,
    required this.playerName,
    required this.prizeWon,
    required this.tournamentName,
  });
}
