enum MaintenanceType {
  preventive('preventive', 'Préventive', 0xFF2196F3),
  corrective('corrective', 'Corrective', 0xFFFF9800),
  emergency('emergency', 'Urgente', 0xFFF44336),
  inspection('inspection', 'Inspection', 0xFF9C27B0);

  final String value;
  final String displayName;
  final int color;

  const MaintenanceType(this.value, this.displayName, this.color);

  static MaintenanceType fromString(String value) {
    return MaintenanceType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => MaintenanceType.preventive,
    );
  }

  @override
  String toString() => displayName;
}
