# FieldLog

FieldLog is a small offline-first field visit logger. An agent can record a shop visit without network access, see today's visits, and retry synchronization when connectivity returns.

## Run

Requires Flutter 3.x and Dart 3.4 or newer.

```bash
flutter pub get
flutter run
```

Run the tests with:

```bash
flutter test
```

## Architecture

Hive CE is the local source of truth. Visits are written locally with a `pending` status before synchronization is attempted. A `SyncCoordinator` processes pending and failed visits sequentially, updates each record independently, and is guarded against overlapping runs.

The app marks a visit `syncing` before calling the fake remote source. On startup, any interrupted `syncing` records are returned to `pending`, so a process termination does not lose work. The fake endpoint uses the visit UUID as an idempotency key and has debug controls for successful uploads, one-time failures, and persistent failures.

Connectivity events trigger a sync, but the app still handles false-positive connectivity signals by recording remote failures and keeping the visit retryable. The manual sync button is available for recovery and demonstration.

## What I would do next

For a production version, I would add durable retry backoff with a next-attempt timestamp, remote acknowledgement metadata, structured logging, and an explicit sync history screen. Photos were intentionally left out because they are optional in the brief and would add storage and upload concerns beyond the core assignment.
