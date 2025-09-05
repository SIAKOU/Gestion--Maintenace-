import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Contract pour la vérification de la connectivité réseau
abstract class NetworkInfo {
  Future<bool> get isConnected;
  Future<ConnectivityResult> get connectivityResult;
  Stream<ConnectivityResult> get onConnectivityChanged;
}

/// Implémentation concrète de NetworkInfo
class NetworkInfoImpl implements NetworkInfo {
  final Connectivity connectivity;

  NetworkInfoImpl({required this.connectivity});

  /// Vérifie si l'appareil est connecté à Internet
  @override
  Future<bool> get isConnected async {
    final result = await connectivity.checkConnectivity();
    return _isConnected(result as ConnectivityResult);
  }

  /// Obtient le résultat détaillé de la connectivité
  @override
  Future<ConnectivityResult> get connectivityResult async {
    final List<ConnectivityResult> result = await connectivity.checkConnectivity();
    return result.first; 
  }

  /// Stream des changements de connectivité
  @override
  Stream<ConnectivityResult> get onConnectivityChanged {
    return connectivity.onConnectivityChanged.map((results) => results.first);
  }

  /// Vérifie si le type de connectivité indique une connexion Internet
  bool _isConnected(ConnectivityResult result) {
    switch (result) {
      case ConnectivityResult.wifi:
      case ConnectivityResult.ethernet:
      case ConnectivityResult.mobile:
      case ConnectivityResult.vpn:
        return true;
      case ConnectivityResult.bluetooth:
      case ConnectivityResult.other:
        // Pour Bluetooth et autres, on suppose une connexion limitée
        return true;
      case ConnectivityResult.none:
        return false;
    }
  }

  /// Obtient le type de connexion sous forme de string lisible
  String getConnectionTypeString(ConnectivityResult result) {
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
        return 'Autre';
      case ConnectivityResult.none:
        return 'Aucune connexion';
    }
  }

  /// Vérifie si la connexion est suffisante pour les uploads
  Future<bool> get isSufficientForUpload async {
    final result = await connectivityResult;
    
    // Pour les uploads, on privilégie WiFi et Ethernet
    return result == ConnectivityResult.wifi || 
           result == ConnectivityResult.ethernet;
  }

  /// Vérifie si on est en roaming (données mobiles à l'étranger)
  Future<bool> get isRoaming async {
    // Cette implémentation peut varier selon les besoins
    // Pour l'instant, on retourne false par défaut
    return false;
  }

  /// Méthode pour écouter les changements de connectivité avec callback
  StreamSubscription<ConnectivityResult> listen(
    Function(ConnectivityResult) onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return onConnectivityChanged.listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }
}
