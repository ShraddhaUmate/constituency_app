import '../../data/models/grievance_model.dart';

abstract class GrievanceRepository {
  Future<GrievanceModel> save(GrievanceModel grievance);
  Future<List<GrievanceModel>> getAll();

  Stream<void> watchChanges();

  /// Uploads one entry and marks it synced. Throws SyncException on failure.
  Future<void> syncOne(String id);
}