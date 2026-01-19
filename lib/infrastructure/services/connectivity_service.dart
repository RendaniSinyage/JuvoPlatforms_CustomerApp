import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  Future<bool> get isConnected async {
    final connectivityResult = await _connectivity.checkConnectivity();
    // checkConnectivity returns a List<ConnectivityResult> in newer versions of connectivity_plus
    // But depending on the version specified in pubspec.yaml, it might return a single ConnectivityResult.
    // Checking pubspec: connectivity_plus: ^6.0.5. In 6.0+, checkConnectivity returns List<ConnectivityResult>.

    return !connectivityResult.contains(ConnectivityResult.none);
  }

  Stream<List<ConnectivityResult>> get onConnectivityChanged => _connectivity.onConnectivityChanged;
}
