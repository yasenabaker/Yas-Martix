import 'package:connectivity_plus/connectivity_plus.dart';

/// Checks the connection before any network action
/// (the course's NetworkManager, behind a contract so tests can fake it).
abstract class NetworkInfo {
  Future<bool> isConnected();
}

class ConnectivityNetworkInfo implements NetworkInfo {
  final Connectivity _connectivity;

  ConnectivityNetworkInfo({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  @override
  Future<bool> isConnected() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return results.any((result) => result != ConnectivityResult.none);
    } catch (_) {
      // If the check itself fails, let the request try:
      // Firebase reports a real network error itself.
      return true;
    }
  }
}
