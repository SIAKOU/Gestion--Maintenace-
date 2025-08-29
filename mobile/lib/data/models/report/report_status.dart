enum ReportStatus {
  draft('draft', 'Brouillon', 0xFF9E9E9E),
  submitted('submitted', 'Soumis', 0xFFFF9800),
  reviewed('reviewed', 'Révisé', 0xFF2196F3),
  approved('approved', 'Approuvé', 0xFF4CAF50);

  final String value;
  final String displayName;
  final int color;

  const ReportStatus(this.value, this.displayName, this.color);

  static ReportStatus fromString(String value) {
    return ReportStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => ReportStatus.draft,
    );
  }

  @override
  String toString() => displayName;
}
