class AdminSettings {
  final String esewaId;
  final String khaltiId;
  final String paymentInstructions;
  final String? qrCodeInfo;
  final bool customCsFormatsEnabled;
  final bool referralEnabled;
  final double referralBonusNpr;
  final bool maintenanceMode;

  const AdminSettings({
    this.esewaId = '9800000001 (Tournament Nepal)',
    this.khaltiId = '9800000002 (Tournament Nepal)',
    this.paymentInstructions =
        'Send the exact NPR amount to our verified eSewa or Khalti ID, include your TN ID in remarks, and upload your transaction screenshot or reference code below. An administrator will verify and credit your wallet.',
    this.qrCodeInfo = 'TN-NEPAL-MERCHANT-QR',
    this.customCsFormatsEnabled = true,
    this.referralEnabled = true,
    this.referralBonusNpr = 25,
    this.maintenanceMode = false,
  });

  AdminSettings copyWith({
    String? esewaId,
    String? khaltiId,
    String? paymentInstructions,
    String? qrCodeInfo,
    bool? customCsFormatsEnabled,
    bool? referralEnabled,
    double? referralBonusNpr,
    bool? maintenanceMode,
  }) {
    return AdminSettings(
      esewaId: esewaId ?? this.esewaId,
      khaltiId: khaltiId ?? this.khaltiId,
      paymentInstructions: paymentInstructions ?? this.paymentInstructions,
      qrCodeInfo: qrCodeInfo ?? this.qrCodeInfo,
      customCsFormatsEnabled: customCsFormatsEnabled ?? this.customCsFormatsEnabled,
      referralEnabled: referralEnabled ?? this.referralEnabled,
      referralBonusNpr: referralBonusNpr ?? this.referralBonusNpr,
      maintenanceMode: maintenanceMode ?? this.maintenanceMode,
    );
  }
}
