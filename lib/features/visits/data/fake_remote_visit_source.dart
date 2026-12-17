import '../domain/visit.dart';

enum FakeFailureMode { none, failNext, failAll }

class FakeRemoteVisitSource {
  FakeFailureMode failureMode = FakeFailureMode.none;
  final Set<String> uploadedIds = {};

  Future<void> upload(Visit visit) async {
    if (failureMode == FakeFailureMode.failAll) {
      throw const FakeRemoteException('Remote endpoint is unavailable');
    }
    if (failureMode == FakeFailureMode.failNext) {
      failureMode = FakeFailureMode.none;
      throw const FakeRemoteException('Simulated one-time failure');
    }
    uploadedIds.add(visit.id);
  }
}

class FakeRemoteException implements Exception {
  const FakeRemoteException(this.message);
  final String message;

  @override
  String toString() => message;
}
