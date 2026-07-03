/// Category of a community report filed against a driver.
/// Kept as a fixed set of categories (rather than free-form labels)
/// so reports are consistent, searchable, and less prone to
/// unstructured/inflammatory labeling.
enum ReportCategory {
  sexualAssault,
  physicalViolence,
  robberyTheft,
  verbalAbuse,
  harassment,
  other,
}

extension ReportCategoryLabel on ReportCategory {
  String get label {
    switch (this) {
      case ReportCategory.sexualAssault:
        return 'Sexual Assualt';
      case ReportCategory.physicalViolence:
        return 'Physical Violence';
      case ReportCategory.robberyTheft:
        return 'Robbery/Theft';
      case ReportCategory.verbalAbuse:
        return 'Verbal Abuse';
      case ReportCategory.harassment:
        return 'Harassment';
      case ReportCategory.other:
        return 'Other';
    }
  }

  static ReportCategory fromString(String value) {
    return ReportCategory.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ReportCategory.other,
    );
  }
}

/// A single community-submitted report about a driver.
class Report {
  final String id;
  final String driverFirstName;
  final String driverSurname;
  final String plateNumber;
  final String vehicleMake; // e.g. Toyota
  final String vehicleModel; // e.g. Corolla
  final String vehicleColour; // e.g. White
  final String platformService; // e.g. Uber, Bolt, InDrive, Other
  final ReportCategory category;
  final String description;
  final String? reporterContact; // optional, for accountability/follow-up
  final DateTime dateReported;

  Report({
    required this.id,
    required this.driverFirstName,
    required this.driverSurname,
    required this.plateNumber,
    required this.vehicleMake,
    required this.vehicleModel,
    required this.vehicleColour,
    required this.platformService,
    required this.category,
    required this.description,
    this.reporterContact,
    required this.dateReported,
  });

  /// Convenience display string, e.g. "White Toyota Corolla".
  String get vehicleDescription =>
      [vehicleColour, vehicleMake, vehicleModel]
          .where((s) => s.trim().isNotEmpty)
          .join(' ');

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'driverFirstName': driverFirstName,
      'driverSurname': driverSurname,
      'plateNumber': plateNumber.toUpperCase().replaceAll(' ', ''),
      'vehicleMake': vehicleMake,
      'vehicleModel': vehicleModel,
      'vehicleColour': vehicleColour,
      'platformService': platformService,
      'category': category.name,
      'description': description,
      'reporterContact': reporterContact,
      'dateReported': dateReported.toIso8601String(),
    };
  }

  factory Report.fromMap(Map<String, dynamic> map) {
    return Report(
      id: map['id'] as String,
      driverFirstName: map['driverFirstName'] as String,
      driverSurname: map['driverSurname'] as String,
      plateNumber: map['plateNumber'] as String,
      vehicleMake: (map['vehicleMake'] as String?) ?? '',
      vehicleModel: (map['vehicleModel'] as String?) ?? '',
      vehicleColour: (map['vehicleColour'] as String?) ?? '',
      platformService: map['platformService'] as String,
      category: ReportCategoryLabel.fromString(map['category'] as String),
      description: map['description'] as String,
      reporterContact: map['reporterContact'] as String?,
      dateReported: DateTime.parse(map['dateReported'] as String),
    );
  }
}

/// Aggregated view of all reports tied to one driver identity
/// (matched by name + surname + plate).
class DriverSummary {
  final String driverFirstName;
  final String driverSurname;
  final String plateNumber;
  final List<Report> reports;

  DriverSummary({
    required this.driverFirstName,
    required this.driverSurname,
    required this.plateNumber,
    required this.reports,
  });

  int get reportCount => reports.length;

  DateTime get mostRecentReport =>
      reports.map((r) => r.dateReported).reduce((a, b) => a.isAfter(b) ? a : b);

  /// Vehicle description taken from the most recently submitted report,
  /// since the same plate could in theory be re-reported with updated
  /// vehicle details (e.g. a resprayed car, or a correction).
  String get vehicleDescription {
    final latest =
        reports.reduce((a, b) => a.dateReported.isAfter(b.dateReported) ? a : b);
    return latest.vehicleDescription;
  }
}
