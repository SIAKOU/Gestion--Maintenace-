import 'package:equatable/equatable.dart';

/// Classe générique pour les réponses paginées
class PaginatedResponse<T> extends Equatable {
  /// Liste des données pour la page actuelle
  final List<T> data;
  
  /// Numéro de la page actuelle (commence à 1)
  final int currentPage;
  
  /// Nombre total de pages
  final int totalPages;
  
  /// Nombre total d'éléments
  final int totalItems;
  
  /// Nombre d'éléments par page
  final int itemsPerPage;
  
  /// Indique s'il y a plus de pages après la page actuelle
  final bool hasMore;
  
  /// Indique s'il y a des pages avant la page actuelle
  final bool hasPrevious;

  const PaginatedResponse({
    required this.data,
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
  }) : hasMore = currentPage < totalPages,
       hasPrevious = currentPage > 1;

  /// Constructeur pour créer une réponse vide
  const PaginatedResponse.empty()
      : data = const [],
        currentPage = 1,
        totalPages = 0,
        totalItems = 0,
        itemsPerPage = 0,
        hasMore = false,
        hasPrevious = false;

  /// Crée une nouvelle instance avec des données supplémentaires (pour le load more)
  PaginatedResponse<T> copyWithMoreData(List<T> newData) {
    return PaginatedResponse<T>(
      data: [...data, ...newData],
      currentPage: currentPage,
      totalPages: totalPages,
      totalItems: totalItems,
      itemsPerPage: itemsPerPage,
    );
  }

  /// Crée une nouvelle instance avec une page mise à jour
  PaginatedResponse<T> copyWithPage(int newPage) {
    return PaginatedResponse<T>(
      data: data,
      currentPage: newPage,
      totalPages: totalPages,
      totalItems: totalItems,
      itemsPerPage: itemsPerPage,
    );
  }

  @override
  List<Object?> get props => [
        data,
        currentPage,
        totalPages,
        totalItems,
        itemsPerPage,
        hasMore,
        hasPrevious,
      ];

  @override
  String toString() {
    return 'PaginatedResponse{'
        'data: ${data.length} items, '
        'currentPage: $currentPage, '
        'totalPages: $totalPages, '
        'totalItems: $totalItems, '
        'itemsPerPage: $itemsPerPage, '
        'hasMore: $hasMore, '
        'hasPrevious: $hasPrevious'
        '}';
  }
}
