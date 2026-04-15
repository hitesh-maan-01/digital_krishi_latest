import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<bool>? _subscription;

  bool _isConnected = true;
  bool get isConnected => _isConnected;

  /// Check if device has internet connectivity
  Future<bool> checkConnectivity() async {
    try {
      final ConnectivityResult result = await _connectivity.checkConnectivity();

      // If no connectivity, return false
      if (result == ConnectivityResult.none) {
        _isConnected = false;
        return false;
      }

      // Check actual internet access by pinging a reliable server
      return await hasInternetAccess();
    } catch (e) {
      _isConnected = false;
      return false;
    }
  }

  /// Verify actual internet access (not just WiFi/mobile connection)
  Future<bool> hasInternetAccess() async {
    try {
      final result = await InternetAddress.lookup(
        'google.com',
      ).timeout(const Duration(seconds: 5));

      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        _isConnected = true;
        return true;
      }
      _isConnected = false;
      return false;
    } on SocketException catch (_) {
      _isConnected = false;
      return false;
    } on TimeoutException catch (_) {
      _isConnected = false;
      return false;
    }
  }

  /// Listen to connectivity changes
  Stream<bool> connectivityStream() async* {
    // Check initial connectivity
    yield await checkConnectivity();

    // Listen for changes
    await for (final ConnectivityResult result
        in _connectivity.onConnectivityChanged) {
      if (result == ConnectivityResult.none) {
        _isConnected = false;
        yield false;
      } else {
        // Verify actual internet access
        final hasInternet = await hasInternetAccess();
        yield hasInternet;
      }
    }
  }

  /// Start monitoring connectivity
  void startMonitoring(void Function(bool) onConnectivityChanged) {
    _subscription = connectivityStream().listen(onConnectivityChanged);
  }

  /// Stop monitoring
  void stopMonitoring() {
    _subscription?.cancel();
  }

  void dispose() {
    _subscription?.cancel();
  }
}
