import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/usecases/usecase.dart';
import 'package:maintenance_pro/domain/entities/intervention_entity.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class GetInterventionsUseCase 
    implements UseCase<List<InterventionEntity>, GetInterventionsParams> {
  final MaintenanceRepository repository;

  GetInterventionsUseCase(this.repository);

  @override
  Future<Either<Failure, List<InterventionEntity>>> call(
    GetInterventionsParams params,
  ) async {
    final result = await repository.getMaintenances(
      page: params.page,
      limit: params.limit,
      status: params.status,
      type: params.type,
      urgency: params.urgency,
      search: params.search,
    );

    return result.map((maintenances) => 
      maintenances.map((maintenance) => 
        InterventionEntity.fromMaintenanceEntity(maintenance)
      ).toList(),
    );
  }

  // Call method with named parameters for backward compatibility
  Future<Either<Failure, List<InterventionEntity>>> callWithParams({
    int page = 1,
    int limit = 10,
    String? status,
    String? type,
    String? urgency,
    String? search,
  }) {
    return call(GetInterventionsParams(
      page: page,
      limit: limit,
      status: status,
      type: type,
      urgency: urgency,
      search: search,
    ));
  }
}

class GetInterventionsParams {
  final int page;
  final int limit;
  final String? status;
  final String? type;
  final String? urgency;
  final String? search;

  const GetInterventionsParams({
    this.page = 1,
    this.limit = 10,
    this.status,
    this.type,
    this.urgency,
    this.search,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetInterventionsParams &&
        other.page == page &&
        other.limit == limit &&
        other.status == status &&
        other.type == type &&
        other.urgency == urgency &&
        other.search == search;
  }

  @override
  int get hashCode {
    return page.hashCode ^
        limit.hashCode ^
        status.hashCode ^
        type.hashCode ^
        urgency.hashCode ^
        search.hashCode;
  }

  @override
  String toString() {
    return 'GetInterventionsParams(page: $page, limit: $limit, status: $status, type: $type, urgency: $urgency, search: $search)';
  }
}
