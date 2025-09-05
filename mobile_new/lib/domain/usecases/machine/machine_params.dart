// lib/domain/usecases/machine/machine_params.dart

import '../../../core/usecases/usecase.dart';

/// Paramètres pour obtenir la liste des machines
class GetMachinesParams extends PaginationParams {
  final String? status;
  final String? department;

  const GetMachinesParams({
    super.page,
    super.limit,
    super.search,
    this.status,
    this.department,
  });

  @override
  List<Object?> get props => [page, limit, search, status, department];
}

/// Paramètres pour obtenir le détail d'une machine
class GetMachineDetailParams extends Params {
  final String machineId;

  const GetMachineDetailParams({
    required this.machineId,
  });

  @override
  List<Object?> get props => [machineId];
}

/// Paramètres pour mettre à jour le statut d'une machine
class UpdateMachineStatusParams extends Params {
  final String machineId;
  final String status;
  final String? reason;
  final String? notes;

  const UpdateMachineStatusParams({
    required this.machineId,
    required this.status,
    this.reason,
    this.notes,
  });

  @override
  List<Object?> get props => [machineId, status, reason, notes];
}

/// Paramètres pour rechercher des machines
class SearchMachinesParams extends PaginationParams {
  final String query;
  final List<String>? departments;
  final List<String>? statuses;
  final List<String>? types;

  const SearchMachinesParams({
    required this.query,
    this.departments,
    this.statuses,
    this.types,
    super.page,
    super.limit,
  }) : super(search: query);

  @override
  List<Object?> get props => [query, departments, statuses, types, page, limit];
}

/// Paramètres pour créer une nouvelle machine
class CreateMachineParams extends Params {
  final String name;
  final String code;
  final String type;
  final String department;
  final String manufacturer;
  final String model;
  final String? serialNumber;
  final DateTime? purchaseDate;
  final DateTime? warrantyExpiry;
  final String? location;
  final String? description;
  final Map<String, dynamic>? specifications;
  final List<String>? images;

  const CreateMachineParams({
    required this.name,
    required this.code,
    required this.type,
    required this.department,
    required this.manufacturer,
    required this.model,
    this.serialNumber,
    this.purchaseDate,
    this.warrantyExpiry,
    this.location,
    this.description,
    this.specifications,
    this.images,
  });

  @override
  List<Object?> get props => [
        name,
        code,
        type,
        department,
        manufacturer,
        model,
        serialNumber,
        purchaseDate,
        warrantyExpiry,
        location,
        description,
        specifications,
        images,
      ];
}

/// Paramètres pour mettre à jour une machine
class UpdateMachineParams extends Params {
  final String machineId;
  final String? name;
  final String? code;
  final String? type;
  final String? department;
  final String? manufacturer;
  final String? model;
  final String? serialNumber;
  final DateTime? purchaseDate;
  final DateTime? warrantyExpiry;
  final String? location;
  final String? description;
  final Map<String, dynamic>? specifications;
  final List<String>? images;

  const UpdateMachineParams({
    required this.machineId,
    this.name,
    this.code,
    this.type,
    this.department,
    this.manufacturer,
    this.model,
    this.serialNumber,
    this.purchaseDate,
    this.warrantyExpiry,
    this.location,
    this.description,
    this.specifications,
    this.images,
  });

  @override
  List<Object?> get props => [
        machineId,
        name,
        code,
        type,
        department,
        manufacturer,
        model,
        serialNumber,
        purchaseDate,
        warrantyExpiry,
        location,
        description,
        specifications,
        images,
      ];
}

/// Paramètres pour supprimer une machine
class DeleteMachineParams extends Params {
  final String machineId;
  final String reason;

  const DeleteMachineParams({
    required this.machineId,
    required this.reason,
  });

  @override
  List<Object?> get props => [machineId, reason];
}

/// Paramètres pour obtenir l'historique d'une machine
class GetMachineHistoryParams extends PaginationParams {
  final String machineId;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? eventType;

  const GetMachineHistoryParams({
    required this.machineId,
    this.startDate,
    this.endDate,
    this.eventType,
    super.page,
    super.limit,
  });

  @override
  List<Object?> get props => [
        machineId,
        startDate,
        endDate,
        eventType,
        page,
        limit,
      ];
}
