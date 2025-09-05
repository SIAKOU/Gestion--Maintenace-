import 'package:json_annotation/json_annotation.dart';
import 'machine_status.dart';
import 'package:maintenance_pro/domain/entities/machine_entity.dart';

part 'machine_model.g.dart';

@JsonSerializable()
class MachineModel {
  final int id;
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
  final DateTime createdAt;
  final DateTime updatedAt;

  MachineModel({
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

  MachineStatus get statusEnum => MachineStatus.fromString(status);

  factory MachineModel.fromJson(Map<String, dynamic> json) =>
      _$MachineModelFromJson(json);

  Map<String, dynamic> toJson() => _$MachineModelToJson(this);

  MachineEntity toEntity() {
    return MachineEntity(
      id: id.toString(),
      name: name,
      reference: reference,
      brand: brand,
      model: model,
      serialNumber: serialNumber,
      location: location,
      department: department,
      description: description,
      installationDate: installationDate,
      warrantyEndDate: warrantyEndDate,
      status: status,
      priority: priority,
      maintenanceSchedule: maintenanceSchedule,
      lastMaintenanceDate: lastMaintenanceDate,
      nextMaintenanceDate: nextMaintenanceDate,
      image: image,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  String toString() {
    return 'MachineModel(id: $id, name: $name, reference: $reference, status: $status)';
  }
}
