import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/exceptions.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/network/network_info.dart';
import 'package:maintenance_pro/data/datasources/local/local_datasource.dart';
import 'package:maintenance_pro/data/datasources/remote/report_remote_datasource.dart';
import 'package:maintenance_pro/data/models/report/report_model.dart';
import 'package:maintenance_pro/domain/entities/report_entity.dart';
import 'package:maintenance_pro/domain/repositories/report_repository.dart';

class ReportRepositoryImpl implements ReportRepository {
  final ReportRemoteDataSource remoteDataSource;
  final LocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  ReportRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<ReportEntity>>> getReports({
    int page = 1,
    int limit = 20,
    String? status,
    String? technicianId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        // Retourner les données en cache si disponible
        final cachedReports = await localDataSource.getCachedReports();
        if (cachedReports.isNotEmpty) {
          return Right(cachedReports.map((e) => e.toEntity()).toList());
        }
        return Left(NetworkFailure('Aucune connexion internet'));
      }

      final reports = await remoteDataSource.getReports(
        page: page,
        limit: limit,
        status: status,
        technicianId: technicianId,
        startDate: startDate,
        endDate: endDate,
      );

      // Mettre en cache si c'est la première page
      if (page == 1) {
        await localDataSource.cacheReports(reports);
      }

      return Right(reports.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      // Retourner le cache en cas d'erreur réseau
      final cachedReports = await localDataSource.getCachedReports();
      if (cachedReports.isNotEmpty) {
        return Right(cachedReports.map((e) => e.toEntity()).toList());
      }
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la récupération des rapports: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, ReportEntity>> getReportDetail(String reportId) async {
    try {
      if (!await networkInfo.isConnected) {
        return Left(NetworkFailure('Aucune connexion internet'));
      }

      final report = await remoteDataSource.getReportDetail(reportId);
      return Right(report.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la récupération des détails du rapport: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, ReportEntity>> createReport(ReportModel report) async {
    try {
      if (!await networkInfo.isConnected) {
        return Left(NetworkFailure('Aucune connexion internet'));
      }

      final createdReport = await remoteDataSource.createReport(report);
      
      // Ajouter au cache local
      await localDataSource.addCachedReport(createdReport);
      
      return Right(createdReport.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la création du rapport: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, ReportEntity>> updateReport(ReportModel report) async {
    try {
      if (!await networkInfo.isConnected) {
        return Left(NetworkFailure('Aucune connexion internet'));
      }

      final updatedReport = await remoteDataSource.updateReport(report);
      
      // Mettre à jour le cache local
      await localDataSource.updateCachedReport(updatedReport);
      
      return Right(updatedReport.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la mise à jour du rapport: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteReport(String reportId) async {
    try {
      if (!await networkInfo.isConnected) {
        return Left(NetworkFailure('Aucune connexion internet'));
      }

      await remoteDataSource.deleteReport(reportId);
      
      // Supprimer du cache local
      await localDataSource.removeCachedReport(reportId);
      
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la suppression du rapport: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, ReportEntity>> submitReport(String reportId) async {
    try {
      if (!await networkInfo.isConnected) {
        return Left(NetworkFailure('Aucune connexion internet'));
      }

      final submittedReport = await remoteDataSource.submitReport(reportId);
      
      // Mettre à jour le cache local
      await localDataSource.updateCachedReport(submittedReport);
      
      return Right(submittedReport.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la soumission du rapport: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, String>> uploadReportAttachment(
    String reportId,
    String filePath,
    String description,
  ) async {
    try {
      if (!await networkInfo.isConnected) {
        return Left(NetworkFailure('Aucune connexion internet'));
      }

      final attachmentUrl = await remoteDataSource.uploadReportAttachment(
        reportId,
        filePath,
        description,
      );
      
      return Right(attachmentUrl);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de l\'upload du fichier: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<ReportEntity>>> getMyReports({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        // Filtrer mes rapports depuis le cache
        final cachedReports = await localDataSource.getCachedReports();
        final myReports = cachedReports.where((report) => 
          report.technicianId == (await localDataSource.getCurrentUser())?.id
        ).toList();
        
        return Right(myReports.map((e) => e.toEntity()).toList());
      }

      final reports = await remoteDataSource.getMyReports(
        page: page,
        limit: limit,
        status: status,
      );
      return Right(reports.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la récupération de mes rapports: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Map<String, int>>> getReportStats() async {
    try {
      if (!await networkInfo.isConnected) {
        // Calculer les stats depuis le cache
        final cachedReports = await localDataSource.getCachedReports();
        final stats = <String, int>{};
        
        for (var report in cachedReports) {
          stats[report.status] = (stats[report.status] ?? 0) + 1;
        }
        
        return Right(stats);
      }

      final stats = await remoteDataSource.getReportStats();
      return Right(stats);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la récupération des statistiques de rapports: ${e.toString()}'));
    }
  }
}
