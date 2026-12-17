import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:fieldlog/features/visits/data/fake_remote_visit_source.dart';
import 'package:fieldlog/features/visits/data/visit_repository_impl.dart';
import 'package:fieldlog/features/visits/domain/sync_status.dart';
import 'package:fieldlog/features/visits/domain/visit.dart';
import 'package:fieldlog/features/visits/sync/sync_coordinator.dart';

class MockVisitRepository extends Mock implements VisitRepositoryImpl {}

class VisitFake extends Fake implements Visit {}

Visit sampleVisit(
        {required String id,
        required DateTime date,
        SyncStatus status = SyncStatus.pending}) =>
    Visit(
      id: id,
      shopName: 'Shop $id',
      outcome: 'Successful',
      note: '',
      visitedAt: date,
      syncStatus: status,
      attemptCount: 0,
    );

void main() {
  late MockVisitRepository repository;
  late FakeRemoteVisitSource remote;
  late SyncCoordinator coordinator;

  setUpAll(() {
    registerFallbackValue(VisitFake());
  });

  setUp(() {
    repository = MockVisitRepository();
    remote = FakeRemoteVisitSource();
    coordinator = SyncCoordinator(repository, remote);
  });

  test('syncs pending visits from all dates', () async {
    final visits = [
      sampleVisit(id: 'today', date: DateTime.now()),
      sampleVisit(id: 'old', date: DateTime(2020)),
    ];
    when(() => repository.getPending()).thenReturn(visits);
    when(() => repository.update(any())).thenAnswer((_) async {});

    await coordinator.syncPendingVisits();

    expect(remote.uploadedIds, {'today', 'old'});
    verify(() => repository.update(any(
            that: predicate<Visit>((v) => v.syncStatus == SyncStatus.synced))))
        .called(2);
  });

  test('marks a failure and retries it successfully later', () async {
    final visit = sampleVisit(id: 'retry', date: DateTime.now());
    when(() => repository.getPending()).thenReturn([visit]);
    when(() => repository.update(any())).thenAnswer((_) async {});
    remote.failureMode = FakeFailureMode.failNext;

    await coordinator.syncPendingVisits();

    final failed = verify(() => repository.update(captureAny(
            that: predicate<Visit>((v) => v.syncStatus == SyncStatus.failed))))
        .captured
        .single as Visit;
    expect(failed.attemptCount, 1);

    reset(repository);
    when(() => repository.getPending()).thenReturn([failed]);
    when(() => repository.update(any())).thenAnswer((_) async {});
    await coordinator.syncPendingVisits();

    expect(remote.uploadedIds, {'retry'});
    verify(() => repository.update(any(
            that: predicate<Visit>((v) => v.syncStatus == SyncStatus.synced))))
        .called(1);
  });

  test('ignores overlapping synchronization calls', () async {
    final visit = sampleVisit(id: 'one', date: DateTime.now());
    when(() => repository.getPending()).thenReturn([visit]);
    when(() => repository.update(any())).thenAnswer((_) async {});

    await Future.wait(
        [coordinator.syncPendingVisits(), coordinator.syncPendingVisits()]);

    verify(() => repository.getPending()).called(1);
  });
}
