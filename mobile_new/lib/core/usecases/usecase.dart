// lib/core/usecases/usecase.dart

// ignore_for_file: avoid_types_as_parameter_names

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../errors/failures.dart';

/// Interface de base pour tous les use cases
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// Classe pour les use cases sans paramètres
class NoParams extends Equatable {
  const NoParams();
  
  @override
  List<Object?> get props => [];
}

/// Classe de base pour les paramètres des use cases
abstract class Params extends Equatable {
  const Params();
}

/// Paramètres pour la pagination
class PaginationParams extends Params {
  final int page;
  final int limit;
  final String? search;

  const PaginationParams({
    this.page = 1,
    this.limit = 20,
    this.search,
  });

  @override
  List<Object?> get props => [page, limit, search];
}
