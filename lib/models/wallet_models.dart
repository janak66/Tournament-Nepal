enum TransactionType {
  deposit('Deposit'),
  entryFee('Entry Fee'),
  prizeWin('Prize Winning'),
  withdrawal('Withdrawal'),
  refund('Refund'),
  referralBonus('Referral Bonus');

  final String label;
  const TransactionType(this.label);

  bool get isCredit =>
      this == deposit || this == prizeWin || this == refund || this == referralBonus;
}

enum TransactionStatus {
  pending('Pending'),
  completed('Completed'),
  rejected('Rejected'),
  cancelled('Cancelled');

  final String label;
  const TransactionStatus(this.label);
}

class WalletBalance {
  final String userId;
  final double available;
  final double pending;
  final DateTime updatedAt;

  const WalletBalance({
    required this.userId,
    required this.available,
    required this.pending,
    required this.updatedAt,
  });

  WalletBalance copyWith({double? available, double? pending, DateTime? updatedAt}) {
    return WalletBalance(
      userId: userId,
      available: available ?? this.available,
      pending: pending ?? this.pending,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class WalletTransaction {
  final String id;
  final String userId;
  final TransactionType type;
  final double amount;
  final TransactionStatus status;
  final String description;
  final String? referenceId;
  final DateTime createdAt;

  const WalletTransaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.status,
    required this.description,
    this.referenceId,
    required this.createdAt,
  });
}
