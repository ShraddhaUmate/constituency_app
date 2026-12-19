import 'package:constituency_app/core/errors/sync_exception.dart';
import 'package:constituency_app/data/datasources/grievance_local_datasource.dart';
import 'package:constituency_app/data/datasources/grievance_remote_datasource.dart';
import 'package:constituency_app/data/models/grievance_model.dart';
import 'package:constituency_app/data/repositories/grievance_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLocal extends Mock implements GrievanceLocalDataSource {}

class MockRemote extends Mock implements GrievanceRemoteDataSource {}

class FakeGrievance extends Fake implements GrievanceModel {}

GrievanceModel sample({SyncStatus status = SyncStatus.pending}) {
  return GrievanceModel(
    id: 'abcdef12-0000-0000-0000-000000000000',
    citizenName: 'Ramesh Patil',
    mobile: '9876543210',
    clientId: 'c1',
    clientName: 'Siddharth Shirole',
    wardId: 'c1w1',
    wardName: 'Deccan Gymkhana',
    category: 'Water Supply',
    sentiment: 'Negative',
    createdAt: DateTime(2026, 12, 20, 10, 30),
    status: status,
  );
}

void main() {
  late MockLocal local;
  late MockRemote remote;
  late GrievanceRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(FakeGrievance()));

  setUp(() {
    local = MockLocal();
    remote = MockRemote();
    repository = GrievanceRepositoryImpl(local, remote);
  });

  group('GrievanceRepositoryImpl.syncOne', () {
    test('uploads a pending entry, then marks it synced', () async {
      final g = sample();
      when(() => local.getById(g.id)).thenReturn(g);
      when(() => remote.upload(any())).thenAnswer((_) async {});
      when(() => local.markSynced(g.id)).thenAnswer((_) async {});

      await repository.syncOne(g.id);

      verifyInOrder([
            () => remote.upload(any()),
            () => local.markSynced(g.id),
      ]);
    });

    test('skips an entry that is already synced (no duplicate upload)',
            () async {
          final g = sample(status: SyncStatus.synced);
          when(() => local.getById(g.id)).thenReturn(g);

          await repository.syncOne(g.id);

          verifyNever(() => remote.upload(any()));
          verifyNever(() => local.markSynced(any()));
        });

    test('keeps the entry pending when the upload fails', () async {
      final g = sample();
      when(() => local.getById(g.id)).thenReturn(g);
      when(() => remote.upload(any()))
          .thenAnswer((_) async => throw const SyncException('No internet'));

      await expectLater(
        repository.syncOne(g.id),
        throwsA(isA<SyncException>()),
      );

      verifyNever(() => local.markSynced(any()));
    });
  });

  group('GrievanceModel', () {
    test('survives a JSON round trip (what Hive stores)', () {
      final original = sample();
      final copy = GrievanceModel.fromJson(original.toJson());

      expect(copy.id, original.id);
      expect(copy.citizenName, original.citizenName);
      expect(copy.status, SyncStatus.pending);
      expect(copy.createdAt, original.createdAt);
    });
  });
}