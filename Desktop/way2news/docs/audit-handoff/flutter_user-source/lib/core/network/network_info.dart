import 'package:connectivity_plus/connectivity_plus.dart' as conn;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Observes network connectivity and exposes online/offline state.
class NetworkInfo {
  NetworkInfo(this._connectivity);
  final conn.Connectivity _connectivity;

  Stream<bool> get connectionStream async* {
    final initial = await _connectivity.checkConnectivity();
    yield _isConnected(initial);
    yield* _connectivity.onConnectivityChanged.map(_isConnected);
  }

  Future<bool> get isConnected async {
    final result = await _connectivity.checkConnectivity();
    return _isConnected(result);
  }

  bool _isConnected(List<conn.ConnectivityResult> results) {
    return results.any((r) => r != conn.ConnectivityResult.none);
  }
}

final connectivityProvider = Provider<conn.Connectivity>(
  (ref) => conn.Connectivity(),
);

final networkInfoProvider = Provider<NetworkInfo>((ref) {
  return NetworkInfo(ref.watch(connectivityProvider));
});

final isOnlineProvider = StreamProvider<bool>((ref) {
  return ref.watch(networkInfoProvider).connectionStream;
});
