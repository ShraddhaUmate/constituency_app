import 'dart:convert';
import 'dart:io';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../models/grievance_model.dart';

class GrievanceLocalDataSource {
  static const boxName = 'grievances';

  Box<String> get _box => Hive.box<String>(boxName);

  /// Key = grievance id, value = JSON string.
  Future<void> save(GrievanceModel grievance) =>
      _box.put(grievance.id, jsonEncode(grievance.toJson()));

  List<GrievanceModel> getAll() {
    final list = _box.values
        .map((s) => GrievanceModel.fromJson(
      jsonDecode(s) as Map<String, dynamic>,
    ))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt)); // newest first
    return list;
  }
  /// Fires every time the box changes (new entry, status update).
  Stream<void> watch() => _box.watch().map((_) {});

  GrievanceModel? getById(String id) {
    final raw = _box.get(id);
    if (raw == null) return null;
    return GrievanceModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> markSynced(String id) async {
    final grievance = getById(id);
    if (grievance == null) return;
    await save(grievance.copyWith(status: SyncStatus.synced));
  }
  /// Copies the picker's temporary file into permanent app storage.
  Future<String> persistPhoto(String tempPath, String id) async {
    final dir = await getApplicationDocumentsDirectory();
    final photosDir = Directory('${dir.path}/grievance_photos');
    if (!await photosDir.exists()) {
      await photosDir.create(recursive: true);
    }
    final ext = tempPath.contains('.') ? tempPath.split('.').last : 'jpg';
    final saved = await File(tempPath).copy('${photosDir.path}/$id.$ext');
    return saved.path;
  }
}