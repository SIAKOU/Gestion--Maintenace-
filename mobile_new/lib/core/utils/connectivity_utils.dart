// lib/core/utils/connectivity_utils.dart

import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import '../errors/exceptions.dart';

/// Classe utilitaire pour la gestion de la connectivité
class ConnectivityUtils {
  final Connectivity _connectivity = Connectivity();

  /// Vérifie l'état de la connectivité
  Future<bool> get isConnected async {
    if (kIsWeb) {
      // Sur le web, on suppose généralement une connexion
      return true;
    }

    try {
      final connectivityResult = await _connectivity.checkConnectivity();
      return _isConnected(connectivityResult as ConnectivityResult);
    } catch (e) {
      // En cas d'erreur, on suppose une déconnexion
      return false;
    }
  }

  /// Vérifie si le type de connectivité indique une connexion
  bool _isConnected(ConnectivityResult result) {
    return result != ConnectivityResult.none;
  }

  /// Obtient le type de connexion actuel
  Future<Object> get connectionType async {
    try {
      return await _connectivity.checkConnectivity();
    } catch (e) {
      return ConnectivityResult.none;
    }
  }

  /// Écoute les changements de connectivité
  Stream<List<ConnectivityResult>> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged;
  }

  /// Écoute les changements d'état de connexion (booléen)
  Stream<bool> get onConnectionStatusChanged {
    return _connectivity.onConnectivityChanged.map(_isConnected as bool Function(List<ConnectivityResult> event));
  }

  /// Vérifie si la connexion est via WiFi
  Future<bool> get isWiFi async {
    final result = await connectionType;
    return result == ConnectivityResult.wifi;
  }

  /// Vérifie si la connexion est via mobile data
  Future<bool> get isMobile async {
    final result = await connectionType;
    return result == ConnectivityResult.mobile;
  }

  /// Vérifie si la connexion est via Ethernet
  Future<bool> get isEthernet async {
    final result = await connectionType;
    return result == ConnectivityResult.ethernet;
  }

  /// Vérifie si la connexion est via Bluetooth
  Future<bool> get isBluetooth async {
    final result = await connectionType;
    return result == ConnectivityResult.bluetooth;
  }

  /// Obtient une description lisible du type de connexion
  Future<String> get connectionDescription async {
    final result = await connectionType;

    switch (result) {
      case ConnectivityResult.wifi:
        return 'Wi-Fi';
      case ConnectivityResult.mobile:
        return 'Données mobiles';
      case ConnectivityResult.ethernet:
        return 'Ethernet';
      case ConnectivityResult.bluetooth:
        return 'Bluetooth';
      case ConnectivityResult.vpn:
        return 'VPN';
      case ConnectivityResult.other:
        return 'Autre type de connexion';
      case ConnectivityResult.none:
        return 'Aucune connexion';
      default:
        return 'Type de connexion inconnu';
    }
  }

  /// Vérifie si la connexion est suffisante pour les opérations critiques
  Future<bool> get hasSufficientConnection async {
    final result = await connectionType;
    
    // Pour les opérations critiques, on peut vouloir éviter les connexions lentes
    return result == ConnectivityResult.wifi || 
           result == ConnectivityResult.ethernet ||
           result == ConnectivityResult.mobile;
  }

  /// Attends qu'une connexion soit disponible
  Future<void> waitForConnection({Duration timeout = const Duration(seconds: 30)}) async {
    final startTime = DateTime.now();
    
    while (DateTime.now().difference(startTime) < timeout) {
      if (await isConnected) {
        return;
      }
      await Future.delayed(const Duration(seconds: 1));
    }
    
    throw TimeoutException('Connection timeout after $timeout');
  }

  /// Exécute une fonction seulement si une connexion est disponible
  Future<T> executeWithConnection<T>(
    Future<T> Function() function, {
    String? errorMessage,
  }) async {
    if (!await isConnected) {
      throw NetworkException(errorMessage ?? 'No internet connection');
    }

    return await function();
  }

  /// Gère une opération avec reprise automatique en cas de perte de connexion
  Future<T> executeWithRetry<T>(
    Future<T> Function() function, {
    int maxRetries = 3,
    Duration retryDelay = const Duration(seconds: 2),
  }) async {
    int attempt = 0;
    
    while (true) {
      try {
        // Vérifier la connexion avant chaque tentative
        if (!await isConnected) {
          throw NetworkException('No internet connection');
        }
        
        return await function();
      } catch (e) {
        attempt++;
        
        // Si on a dépassé le nombre maximum de tentatives, on relance l'erreur
        if (attempt > maxRetries) {
          rethrow;
        }
        
        // Attendre avant de réessayer
        await Future.delayed(retryDelay * attempt);
      }
    }
  }
}

/// Singleton global pour la gestion de la connectivité
final connectivityUtils = ConnectivityUtils();
