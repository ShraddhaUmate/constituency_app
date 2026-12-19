import 'dart:async';

import 'package:get/get.dart';

import '../../core/errors/sync_exception.dart';
import '../../core/services/connectivity_service.dart';
import '../../data/models/grievance_model.dart';
import '../../domain/repositories/grievance_repository.dart';

class SyncQueueController extends GetxController {
  final GrievanceRepository _repository;
  final ConnectivityService _connectivity;
  SyncQueueController(this._repository, this._connectivity);

  RxBool get isOnline => _connectivity.isOnline;

  final grievances = <GrievanceModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  // Sync state
  final isSyncing = false.obs;
  final syncDone = 0.obs;
  final syncTotal = 0.obs;

  /// grievance id -> reason the last upload failed
  final failedMessages = <String, String>{}.obs;

  StreamSubscription<void>? _subscription;

  int get pendingCount =>
      grievances.where((g) => g.status == SyncStatus.pending).length;
  int get syncedCount =>
      grievances.where((g) => g.status == SyncStatus.synced).length;

  @override
  void onInit() {
    super.onInit();
    loadGrievances();
    // Reload automatically whenever the Hive box changes
    _subscription = _repository
        .watchChanges()
        .listen((_) => loadGrievances(silent: true));
  }

  /// [silent] = true avoids the full-screen spinner on background reloads.
  Future<void> loadGrievances({bool silent = false}) async {
    if (!silent) isLoading.value = true;
    errorMessage.value = null;
    try {
      grievances.assignAll(await _repository.getAll());
    } catch (_) {
      errorMessage.value = 'Could not read saved grievances.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> syncNow() async {
    if (isSyncing.value) return; // duplicate prevention layer 2

    if (!await _connectivity.checkNow()) {
      Get.snackbar('Offline', 'Connect to the internet to sync.');
      return;
    }

    final pending = grievances
        .where((g) => g.status == SyncStatus.pending)
        .toList(); // layer 1: pending only
    if (pending.isEmpty) {
      Get.snackbar('Nothing to sync', 'All entries are already synced.');
      return;
    }

    isSyncing.value = true;
    failedMessages.clear();
    syncTotal.value = pending.length;
    syncDone.value = 0;

    var done = 0;
    try {
      for (final g in pending) {
        try {
          await _repository.syncOne(g.id);
          done++;
          syncDone.value = done;
        } on SyncException catch (e) {
          failedMessages[g.id] = e.message;
          // Connection/server problems affect every entry: stop the batch
          if (e.retryable) break;
        } catch (_) {
          failedMessages[g.id] = 'Unexpected error.';
        }
      }
    } finally {
      isSyncing.value = false;
    }

    final remaining = pending.length - done;
    if (remaining == 0) {
      Get.snackbar('Sync complete', '$done entries uploaded.');
    } else {
      Get.snackbar(
        'Sync incomplete',
        '$done uploaded, $remaining still pending. Tap Retry.',
      );
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}