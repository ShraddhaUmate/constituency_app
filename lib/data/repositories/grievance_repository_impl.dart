import 'package:flutter/foundation.dart';

import '../../domain/repositories/grievance_repository.dart';
import '../datasources/grievance_local_datasource.dart';
import '../datasources/grievance_remote_datasource.dart';
import '../models/grievance_model.dart';

class GrievanceRepositoryImpl implements GrievanceRepository {
  final GrievanceLocalDataSource _local;
  final GrievanceRemoteDataSource _remote;

  GrievanceRepositoryImpl(this._local, this._remote);

  @override
  Future<GrievanceModel> save(GrievanceModel grievance) async {
    var toSave = grievance;

    final tempPath = grievance.photoPath;
    if (tempPath != null) {
      try {
        final permanent = await _local.persistPhoto(tempPath, grievance.id);
        toSave = grievance.copyWith(photoPath: permanent);
      } catch (_) {
        // If copying fails, still save the grievance: no data may be lost.
      }
    }

    await _local.save(toSave);
    return toSave;
  }

  @override
  Future<List<GrievanceModel>> getAll() async => _local.getAll();

  @override
  Stream<void> watchChanges() => _local.watch();

  @override
  Future<void> syncOne(String id) async {
    // Re-read the latest copy: duplicate prevention layer 3
    final latest = _local.getById(id);
    if (latest == null || latest.status == SyncStatus.synced) {
      debugPrint('SYNC skip ${id.substring(0, 8)} (already synced)');
      return;
    }

    debugPrint('SYNC upload ${id.substring(0, 8)}');
    await _remote.upload(latest); // throws SyncException on failure
    await _local.markSynced(id); // only after the server confirmed
  }
}