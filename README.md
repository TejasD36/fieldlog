# FieldLog

FieldLog is a small offline-first field visit logger. An agent can record a shop visit without network access, browse visits by date, search and filter the local history, and retry synchronization when connectivity returns.

## Features

- Log a shop visit with shop name, outcome, note, and visit time.
- Persist visits locally so they survive application restarts.
- Browse today, yesterday, or any selected calendar date.
- Search by shop name or note.
- Filter a selected date by outcome: Successful, No answer, Closed, or Follow-up needed.
- Display an individual synchronization status for every visit.
- Tap `Retry needed` to retry the synchronization queue.
- Synchronize pending visits from all dates when manually requested or when connectivity returns.
- Recover visits interrupted while synchronizing after an application restart.
- Simulate successful, one-time failed, or permanently failed remote uploads through the debug menu.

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

Build a debug APK with:

```bash
flutter build apk --debug
```

## Demo and release APK

Click the preview below to open the app walkthrough in Google Drive:

<a href="https://drive.google.com/file/d/1BNPQdNchADhefst14Qj3sTDn-OQ8NdJL/view?usp=drive_link">
  <img src="https://drive.google.com/thumbnail?id=1BNPQdNchADhefst14Qj3sTDn-OQ8NdJL&sz=w1200" alt="FieldLog app walkthrough video" width="720">
</a>

[Open the walkthrough video directly](https://drive.google.com/file/d/1BNPQdNchADhefst14Qj3sTDn-OQ8NdJL/view?usp=drive_link)

[Download the release APK](https://drive.google.com/uc?export=download&id=1oQK-1mqEn-rvM-uhrdVz5Wfa-HcVm4S3) · [Open APK in Google Drive](https://drive.google.com/file/d/1oQK-1mqEn-rvM-uhrdVz5Wfa-HcVm4S3/view?usp=sharing)

The video remains hosted by Google Drive; GitHub displays the thumbnail as a clickable preview rather than embedding the Drive player directly. The files must remain shared with anyone who has the link.

## Architecture

Hive CE is the local source of truth. Visits are written locally with a `pending` status before synchronization is attempted. A `SyncCoordinator` processes pending and failed visits sequentially, updates each record independently, and is guarded against overlapping runs.

The app marks a visit `syncing` before calling the fake remote source. On startup, any interrupted `syncing` records are returned to `pending`, so a process termination does not lose work. The fake endpoint uses the visit UUID as an idempotency key and has debug controls for successful uploads, one-time failures, and persistent failures.

Connectivity events trigger a sync, but the app still handles false-positive connectivity signals by recording remote failures and keeping the visit retryable. The manual sync button is available for recovery and demonstration.

The visits screen keeps the selected date, search query, and outcome filter in the Cubit state. Search and outcome filters refine the selected date; the calendar defaults to today. The top sync action and `Retry needed` chip both process all pending and failed visits, including visits from previous dates.

## Tests

The test suite covers:

- Synchronizing visits from multiple dates.
- Failed synchronization followed by retry.
- Preventing overlapping synchronization operations.
- Recovering interrupted `syncing` records.
- Date labels, date filtering, search, and outcome filtering.
- The failed-status retry interaction.

## What I would do next

For a production version, I would add durable retry backoff with a next-attempt timestamp, remote acknowledgement metadata, structured logging, and an explicit sync history screen. Photos were intentionally left out because they are optional in the brief and would add storage and upload concerns beyond the core assignment.
