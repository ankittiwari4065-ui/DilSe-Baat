enum ReportStatus { open, resolved, dismissed }

class ModerationReport {
  final String id;
  final String reporterName;
  final String targetHostName;
  final String reason;
  final String details;
  final DateTime createdAt;
  final ReportStatus status;

  const ModerationReport({
    required this.id,
    required this.reporterName,
    required this.targetHostName,
    required this.reason,
    required this.details,
    required this.createdAt,
    required this.status,
  });

  ModerationReport copyWith({ReportStatus? status}) {
    return ModerationReport(
      id: id,
      reporterName: reporterName,
      targetHostName: targetHostName,
      reason: reason,
      details: details,
      createdAt: createdAt,
      status: status ?? this.status,
    );
  }
}

class AdminSettings {
  final bool maintenanceMode;
  final double demoWelcomeBonus;
  final double platformFeePercent;
  final bool allowNewHostOnboarding;

  const AdminSettings({
    required this.maintenanceMode,
    required this.demoWelcomeBonus,
    required this.platformFeePercent,
    required this.allowNewHostOnboarding,
  });

  AdminSettings copyWith({
    bool? maintenanceMode,
    double? demoWelcomeBonus,
    double? platformFeePercent,
    bool? allowNewHostOnboarding,
  }) {
    return AdminSettings(
      maintenanceMode: maintenanceMode ?? this.maintenanceMode,
      demoWelcomeBonus: demoWelcomeBonus ?? this.demoWelcomeBonus,
      platformFeePercent: platformFeePercent ?? this.platformFeePercent,
      allowNewHostOnboarding: allowNewHostOnboarding ?? this.allowNewHostOnboarding,
    );
  }
}
