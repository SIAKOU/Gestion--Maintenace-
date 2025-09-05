import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/exceptions.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/network/network_info.dart';
import 'package:maintenance_pro/data/datasources/local/local_datasource.dart';
import 'package:maintenance_pro/data/datasources/remote/report_remote_datasource.dart';
import 'package:maintenance_pro/domain/entities/report_entity.dart';
import 'package:maintenance_pro/domain/entities/report_attachment_entity.dart' as attachment;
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
    String? workType,
    String? technicianId,
    String? machineId,
    String? search,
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
        return const Left(NetworkFailure('Aucune connexion internet'));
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
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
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
  Future<Either<Failure, ReportEntity>> getReportById(String reportId) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      final report = await remoteDataSource.getReportDetail(reportId);
      return Right(report.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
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
  Future<Either<Failure, ReportEntity>> createReport({
    required String title,
    required DateTime workDate,
    required DateTime startTime,
    required DateTime endTime,
    required int duration,
    required String machineId,
    required String technicianId,
    required String workType,
    required String problemDescription,
    required String actionsTaken,
    Map<String, dynamic>? partsUsed,
    Map<String, dynamic>? toolsUsed,
    String? observations,
    String? recommendations,
    String priority = 'medium',
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      final reportData = {
        'title': title,
        'workDate': workDate.toIso8601String(),
        'startTime': startTime.toIso8601String(),
        'endTime': endTime.toIso8601String(),
        'duration': duration,
        'machineId': int.parse(machineId),
        'technicianId': int.parse(technicianId),
        'workType': workType,
        'problemDescription': problemDescription,
        'actionsTaken': actionsTaken,
        'priority': priority,
        if (partsUsed != null) 'partsUsed': partsUsed,
        if (toolsUsed != null) 'toolsUsed': toolsUsed,
        if (observations != null) 'observations': observations,
        if (recommendations != null) 'recommendations': recommendations,
      };

      final createdReport = await remoteDataSource.createReport(reportData);
      
      // Ajouter au cache local
      await localDataSource.addCachedReport(createdReport);
      
      return Right(createdReport.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la création du rapport: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, ReportEntity>> updateReport({
    required String reportId,
    String? title,
    DateTime? workDate,
    DateTime? startTime,
    DateTime? endTime,
    int? duration,
    String? machineId,
    String? workType,
    String? problemDescription,
    String? actionsTaken,
    Map<String, dynamic>? partsUsed,
    Map<String, dynamic>? toolsUsed,
    String? observations,
    String? recommendations,
    String? priority,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      final reportData = <String, dynamic>{};
      if (title != null) reportData['title'] = title;
      if (workDate != null) reportData['workDate'] = workDate.toIso8601String();
      if (startTime != null) reportData['startTime'] = startTime.toIso8601String();
      if (endTime != null) reportData['endTime'] = endTime.toIso8601String();
      if (duration != null) reportData['duration'] = duration;
      if (machineId != null) reportData['machineId'] = int.parse(machineId);
      if (workType != null) reportData['workType'] = workType;
      if (problemDescription != null) reportData['problemDescription'] = problemDescription;
      if (actionsTaken != null) reportData['actionsTaken'] = actionsTaken;
      if (partsUsed != null) reportData['partsUsed'] = partsUsed;
      if (toolsUsed != null) reportData['toolsUsed'] = toolsUsed;
      if (observations != null) reportData['observations'] = observations;
      if (recommendations != null) reportData['recommendations'] = recommendations;
      if (priority != null) reportData['priority'] = priority;

      final updatedReport = await remoteDataSource.updateReport(reportId, reportData);
      
      // Mettre à jour le cache local
      await localDataSource.updateCachedReport(updatedReport);
      
      return Right(updatedReport.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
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
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      // Note: deleteReport n'existe pas encore dans le remote datasource
      // Pour l'instant, on va marquer comme supprimé
      final deleteData = {
        'status': 'deleted',
      };
      
      await remoteDataSource.updateReport(reportId, deleteData);
      
      // Supprimer du cache local
      await localDataSource.removeCachedReport(reportId);
      
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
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
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      final submittedReport = await remoteDataSource.submitReport(reportId);
      
      // Mettre à jour le cache local
      await localDataSource.updateCachedReport(submittedReport);
      
      return Right(submittedReport.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la soumission du rapport: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, ReportEntity>> reviewReport({
    required String reportId,
    required String reviewNotes,
    bool approved = true,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      final reviewData = {
        'reviewNotes': reviewNotes,
        'approved': approved,
        'status': approved ? 'approved' : 'rejected',
      };

      final reviewedReport = await remoteDataSource.updateReport(reportId, reviewData);
      
      // Mettre à jour le cache local
      await localDataSource.updateCachedReport(reviewedReport);
      
      return Right(reviewedReport.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la revue du rapport: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<ReportEntity>>> getTechnicianReports({
    required String technicianId,
    String? status,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        // Filtrer depuis le cache
        final cachedReports = await localDataSource.getCachedReports();
        final technicianReports = cachedReports.where((report) {
          if (report.technicianId.toString() != technicianId) return false;
          if (status != null && report.status != status) return false;
          return true;
        }).toList();
        
        return Right(technicianReports.map((e) => e.toEntity()).toList());
      }

      final reports = await remoteDataSource.getReports(
        technicianId: technicianId,
        status: status,
      );
      return Right(reports.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la récupération des rapports du technicien: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getReportStats() async {
    try {
      if (!await networkInfo.isConnected) {
        // Calculer les stats depuis le cache
        final cachedReports = await localDataSource.getCachedReports();
        final stats = <String, dynamic>{
          'total': cachedReports.length,
          'draft': 0,
          'submitted': 0,
          'approved': 0,
          'rejected': 0,
        };
        
        for (var report in cachedReports) {
          final status = report.status;
          if (stats.containsKey(status)) {
            stats[status] = (stats[status] as int) + 1;
          }
        }
        
        return Right(stats);
      }

      // Note: Pour l'instant on va simuler les stats depuis la liste
      final reports = await remoteDataSource.getReports();
      final stats = <String, dynamic>{
        'total': reports.length,
        'draft': 0,
        'submitted': 0,
        'approved': 0,
        'rejected': 0,
      };
      
      for (var report in reports) {
        final status = report.status;
        if (stats.containsKey(status)) {
          stats[status] = (stats[status] as int) + 1;
        }
      }
      
      return Right(stats);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la récupération des statistiques de rapports: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, String>> exportReports({
    required String format,
    DateTime? startDate,
    DateTime? endDate,
    String? technicianId,
    String? machineId,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      // Note: Cette méthode devra être implémentée dans le remote datasource
      // Pour l'instant, on simule une URL d'export
      final params = {
        'format': format,
        if (startDate != null) 'startDate': startDate.toIso8601String(),
        if (endDate != null) 'endDate': endDate.toIso8601String(),
        if (technicianId != null) 'technicianId': technicianId,
        if (machineId != null) 'machineId': machineId,
      };

      // Simuler un appel d'export - à remplacer par la vraie implémentation
      final exportUrl = '/api/reports/export?${params.entries.map((e) => '${e.key}=${e.value}').join('&')}';
      
      return Right(exportUrl);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de l\'export des rapports: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, attachment.ReportAttachmentEntity>> uploadAttachment({
    required String reportId,
    required String filePath,
    required String fileName,
    required String fileType,
    String? description,
    String? category,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      // Note: Cette méthode devra être implémentée dans le remote datasource
      // Pour l'instant, on simule un attachement
      
      // Simulation d'un upload - à remplacer par la vraie implémentation
      final uploadedAttachment = attachment.ReportAttachmentEntity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        reportId: reportId,
        fileName: fileName,
        originalName: fileName,
        description: description,
        mimeType: fileType,
        fileSize: 0, // Taille à calculer depuis le fichier réel
        filePath: filePath,
        uploadedBy: 'current_user', // À remplacer par l'utilisateur connecté
        uploadedAt: DateTime.now(),
      );
      
      return Right(uploadedAttachment);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de l\'upload de la pièce jointe: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAttachment(
    String reportId,
    String attachmentId,
  ) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      // Note: Cette méthode devra être implémentée dans le remote datasource
      // Pour l'instant, on simule une suppression
      
      // Simuler la suppression de l'attachement
      // await remoteDataSource.deleteAttachment(reportId, attachmentId);
      
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la suppression de la pièce jointe: ${e.toString()}'));
    }
  }
}
