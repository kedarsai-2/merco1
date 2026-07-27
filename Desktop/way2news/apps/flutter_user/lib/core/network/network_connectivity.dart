import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NetworkConnectivity extends ChangeNotifier {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  bool _isConnected = true;
  bool _isOffline = false;
  DateTime? _lastDisconnectedAt;

  bool get isConnected => _isConnected;
  bool get isOffline => _isOffline;
  DateTime? get lastDisconnectedAt => _lastDisconnectedAt;

  NetworkConnectivity() {
    _initialize();
  }

  void _initialize() {
    _connectivitySubscription =
        _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
  }

  Future<void> _updateConnectionStatus(List<ConnectivityResult> results) async {
    final wasConnected = _isConnected;
    _isConnected = !results.contains(ConnectivityResult.none);

    if (!_isConnected) {
      _lastDisconnectedAt = DateTime.now();
      _isOffline = true;
    } else {
      _isOffline = false;
    }

    // If connection status changed, notify listeners
    if (wasConnected != _isConnected) {
      notifyListeners();
    }
  }

  Future<bool> checkConnectivity() async {
    final results = await _connectivity.checkConnectivity();
    _isConnected = !results.contains(ConnectivityResult.none);
    notifyListeners();
    return _isConnected;
  }

  Future<ConnectivityResult?> getConnectivityType() async {
    final results = await _connectivity.checkConnectivity();
    return results.isEmpty ? null : results.first;
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}

final networkConnectivityProvider =
    ChangeNotifierProvider<NetworkConnectivity>((ref) {
  return NetworkConnectivity();
});
