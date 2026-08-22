import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ConnectivityStatus { online, offline }

class ConnectivityService extends StateNotifier<ConnectivityStatus> {
  bool _isOnline = true;

  ConnectivityService() : super(ConnectivityStatus.online);

  void setStatus(ConnectivityStatus status) {
    state = status;
    _isOnline = status == ConnectivityStatus.online;
  }

  // Simulated toggle for demo purposes
  void toggle() {
    setStatus(_isOnline ? ConnectivityStatus.offline : ConnectivityStatus.online);
  }
}

final connectivityProvider = StateNotifierProvider<ConnectivityService, ConnectivityStatus>((ref) {
  return ConnectivityService();
});
