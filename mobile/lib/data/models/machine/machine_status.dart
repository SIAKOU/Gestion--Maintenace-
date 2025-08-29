enum MachineStatus {
  operational('operational', 'Opérationnel', 0xFF4CAF50),
  maintenance('maintenance', 'Maintenance', 0xFFFF9800),
  breakdown('breakdown', 'En panne', 0xFFF44336),
  retired('retired', 'Retiré', 0xFF9E9E9E);

  final String value;
  final String displayName;
  final int color;

  const MachineStatus(this.value, this.displayName, this.color);

  static MachineStatus fromString(String value) {
    return MachineStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => MachineStatus.operational,
    );
  }

  @override
  String toString() => displayName;
}
