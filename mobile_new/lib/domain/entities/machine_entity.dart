import 'package:equatable/equatable.dart';

class MachineEntity extends Equatable {
  final String id;
  final String name;
  final String reference;
  final String? brand;
  final String? model;
  final String? serialNumber;
  final String location;
  final String department;
  final String? description;
  final DateTime? installationDate;
  final DateTime? warrantyEndDate;
  final String status;
  final String priority;
  final String? maintenanceSchedule;
  final DateTime? lastMaintenanceDate;
  final DateTime? nextMaintenanceDate;
  final String? image;
  
  // Aliases pour compatibilité avec les pages UI
  String? get manufacturer => brand;
  String? get imageUrl => image;
  int? get maintenanceIntervalDays => 30; // Valeur par défaut temporaire
  List<dynamic> get maintenanceHistory => []; // Liste vide temporaire
  final DateTime createdAt;
  final DateTime updatedAt;

  const MachineEntity({
    required this.id,
    required this.name,
    required this.reference,
    this.brand,
    this.model,
    this.serialNumber,
    required this.location,
    required this.department,
    this.description,
    this.installationDate,
    this.warrantyEndDate,
    required this.status,
    required this.priority,
    this.maintenanceSchedule,
    this.lastMaintenanceDate,
    this.nextMaintenanceDate,
    this.image,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isOperational => status == 'operational';
  bool get isInMaintenance => status == 'maintenance';
  bool get isInBreakdown => status == 'breakdown';
  bool get isRetired => status == 'retired';
  
  factory MachineEntity.empty() {
    return MachineEntity(
      id: '',
      name: '',
      reference: '',
      location: '',
      department: '',
      status: 'operational',
      priority: 'medium',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        reference,
        brand,
        model,
        serialNumber,
        location,
        department,
        description,
        installationDate,
        warrantyEndDate,
        status,
        priority,
        maintenanceSchedule,
        lastMaintenanceDate,
        nextMaintenanceDate,
        image,
        createdAt,
        updatedAt,
      ];

  MachineEntity copyWith({
    String? id,
    String? name,
    String? reference,
    String? brand,
    String? model,
    String? serialNumber,
    String? location,
    String? department,
    String? description,
    DateTime? installationDate,
    DateTime? warrantyEndDate,
    String? status,
    String? priority,
    String? maintenanceSchedule,
    DateTime? lastMaintenanceDate,
    DateTime? nextMaintenanceDate,
    String? image,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MachineEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      reference: reference ?? this.reference,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      serialNumber: serialNumber ?? this.serialNumber,
      location: location ?? this.location,
      department: department ?? this.department,
      description: description ?? this.description,
      installationDate: installationDate ?? this.installationDate,
      warrantyEndDate: warrantyEndDate ?? this.warrantyEndDate,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      maintenanceSchedule: maintenanceSchedule ?? this.maintenanceSchedule,
      lastMaintenanceDate: lastMaintenanceDate ?? this.lastMaintenanceDate,
      nextMaintenanceDate: nextMaintenanceDate ?? this.nextMaintenanceDate,
      image: image ?? this.image,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
