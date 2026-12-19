enum PaymentProvider {
  esewa('eSewa'),
  khalti('Khalti'),
  manualQr('Manual QR / Bank');

  final String label;
  const PaymentProvider(this.label);
}

enum RequestStatus {
  pending('Pending Verification'),
  approved('Approved'),
  rejected('Rejected');

  final String label;
  const RequestStatus(this.label);
}

class PaymentRequest {
  final String id;
  final String userId;
  final String username;
  final double amount;
  final PaymentProvider provider;
  final String referenceCode;
  final String? proofImagePath;
  final RequestStatus status;
  final String? adminNote;
  final DateTime createdAt;

  const PaymentRequest({
    required this.id,
    required this.userId,
    required this.username,
    required this.amount,
    required this.provider,
    required this.referenceCode,
    this.proofImagePath,
    this.status = RequestStatus.pending,
    this.adminNote,
    required this.createdAt,
  });

  PaymentRequest copyWith({RequestStatus? status, String? adminNote}) => PaymentRequest(
        id: id,
        userId: userId,
        username: username,
        amount: amount,
        provider: provider,
        referenceCode: referenceCode,
        proofImagePath: proofImagePath,
        status: status ?? this.status,
        adminNote: adminNote ?? this.adminNote,
        createdAt: createdAt,
      );
}

class WithdrawalRequest {
  final String id;
  final String userId;
  final String username;
  final double amount;
  final PaymentProvider provider;
  final String accountNumber;
  final String accountHolderName;
  final RequestStatus status;
  final String? adminNote;
  final DateTime createdAt;

  const WithdrawalRequest({
    required this.id,
    required this.userId,
    required this.username,
    required this.amount,
    required this.provider,
    required this.accountNumber,
    required this.accountHolderName,
    this.status = RequestStatus.pending,
    this.adminNote,
    required this.createdAt,
  });

  WithdrawalRequest copyWith({RequestStatus? status, String? adminNote}) =>
      WithdrawalRequest(
        id: id,
        userId: userId,
        username: username,
        amount: amount,
        provider: provider,
        accountNumber: accountNumber,
        accountHolderName: accountHolderName,
        status: status ?? this.status,
        adminNote: adminNote ?? this.adminNote,
        createdAt: createdAt,
      );
}
