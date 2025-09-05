import 'package:equatable/equatable.dart';

/// Modèle standardisé pour les réponses API
class ApiResponse<T> extends Equatable {
  final bool success;
  final String message;
  final T? data;
  final dynamic metadata;
  final DateTime timestamp;

  const ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.metadata,
    required this.timestamp,
  });

  /// Factory pour créer une ApiResponse à partir de JSON
  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    try {
      return ApiResponse<T>(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
        data: fromJsonT != null && json['data'] != null 
            ? fromJsonT(json['data']) 
            : json['data'],
        metadata: json['metadata'],
        timestamp: json['timestamp'] != null 
            ? DateTime.parse(json['timestamp']) 
            : DateTime.now(),
      );
    } catch (e) {
      throw FormatException('Erreur lors du parsing de ApiResponse: $e');
    }
  }

  /// Convertir en JSON
  Map<String, dynamic> toJson(dynamic Function(T?) toJsonT) {
    return {
      'success': success,
      'message': message,
      'data': data != null ? toJsonT(data) : null,
      'metadata': metadata,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Créer une réponse de succès
  factory ApiResponse.success({
    String message = 'Opération réussie',
    T? data,
    dynamic metadata,
  }) {
    return ApiResponse<T>(
      success: true,
      message: message,
      data: data,
      metadata: metadata,
      timestamp: DateTime.now(),
    );
  }

  /// Créer une réponse d'erreur
  factory ApiResponse.error({
    String message = 'Une erreur est survenue',
    T? data,
    dynamic metadata,
  }) {
    return ApiResponse<T>(
      success: false,
      message: message,
      data: data,
      metadata: metadata,
      timestamp: DateTime.now(),
    );
  }

  /// Vérifier si la réponse contient des données
  bool get hasData => data != null;

  /// Vérifier si la réponse contient des métadonnées
  bool get hasMetadata => metadata != null;

  /// Obtenir les métadonnées sous forme de Map
  Map<String, dynamic> get metadataAsMap {
    if (metadata is Map<String, dynamic>) {
      return metadata as Map<String, dynamic>;
    }
    return {};
  }

  /// Obtenir la pagination depuis les métadonnées
  PaginationMetadata? get pagination {
    final meta = metadataAsMap;
    if (meta.containsKey('pagination')) {
      return PaginationMetadata.fromJson(meta['pagination']);
    }
    return null;
  }

  @override
  List<Object?> get props => [success, message, data, metadata, timestamp];

  @override
  String toString() {
    return 'ApiResponse(success: $success, message: $message, data: $data, metadata: $metadata, timestamp: $timestamp)';
  }
}

/// Métadonnées de pagination standardisées
class PaginationMetadata extends Equatable {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;
  final bool hasNextPage;
  final bool hasPrevPage;

  const PaginationMetadata({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  factory PaginationMetadata.fromJson(Map<String, dynamic> json) {
    return PaginationMetadata(
      currentPage: json['currentPage'] ?? 1,
      totalPages: json['totalPages'] ?? 1,
      totalItems: json['totalItems'] ?? 0,
      itemsPerPage: json['itemsPerPage'] ?? 10,
      hasNextPage: json['hasNextPage'] ?? false,
      hasPrevPage: json['hasPrevPage'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentPage': currentPage,
      'totalPages': totalPages,
      'totalItems': totalItems,
      'itemsPerPage': itemsPerPage,
      'hasNextPage': hasNextPage,
      'hasPrevPage': hasPrevPage,
    };
  }

  /// Calculer l'offset pour la pagination
  int get offset => (currentPage - 1) * itemsPerPage;

  /// Vérifier si c'est la première page
  bool get isFirstPage => currentPage == 1;

  /// Vérifier si c'est la dernière page
  bool get isLastPage => currentPage >= totalPages;

  @override
  List<Object?> get props => [
        currentPage,
        totalPages,
        totalItems,
        itemsPerPage,
        hasNextPage,
        hasPrevPage,
      ];

  @override
  String toString() {
    return 'PaginationMetadata(currentPage: $currentPage, totalPages: $totalPages, totalItems: $totalItems, itemsPerPage: $itemsPerPage, hasNextPage: $hasNextPage, hasPrevPage: $hasPrevPage)';
  }
}

/// Extension pour faciliter l'utilisation des ApiResponse
extension ApiResponseExtensions<T> on ApiResponse<T> {
  /// Transformer les données si la réponse est réussie
  ApiResponse<R> map<R>(R Function(T) transformer) {
    if (success && data != null) {
      return ApiResponse<R>.success(
        message: message,
        data: transformer(data as T),
        metadata: metadata,
      );
    }
    return ApiResponse<R>.error(
      message: message,
      metadata: metadata,
    );
  }

  /// Exécuter une action si la réponse est réussie
  void onSuccess(void Function(T) action) {
    if (success && data != null) {
      action(data as T);
    }
  }

  /// Exécuter une action si la réponse est en erreur
  void onError(void Function(String) action) {
    if (!success) {
      action(message);
    }
  }

  /// Lancer une exception si la réponse est en erreur
  T getOrThrow() {
    if (success && data != null) {
      return data as T;
    }
    throw Exception('API Error: $message');
  }

  /// Retourner une valeur par défaut en cas d'erreur
  T getOrElse(T defaultValue) {
    if (success && data != null) {
      return data as T;
    }
    return defaultValue;
  }
}
