import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

class ConnectivityService extends GetxService {
  final Connectivity _connectivity;
  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final isOnline = true.obs;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  @override
  void onInit() {
    super.onInit();
    _connectivity.checkConnectivity().then(_update);
    _subscription = _connectivity.onConnectivityChanged.listen(_update);
  }

  void _update(List<ConnectivityResult> results) {
    isOnline.value = results.any((r) => r != ConnectivityResult.none);
  }

  /// Fresh check, used right before a sync starts.
  Future<bool> checkNow() async {
    _update(await _connectivity.checkConnectivity());
    return isOnline.value;
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}