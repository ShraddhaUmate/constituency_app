# Constituency Dashboard & Offline-First Field Sync App

A Flutter app for **The Strelema** practical assessment (Stage 2).
Leadership can view constituency statistics for 7 political clients, and
field workers can log citizen grievances **without internet**, then sync
them later.

- **Author:** Shraddha Umate
- **State management:** GetX
- **Local storage:** Hive
- **Networking:** Dio (mock REST API)
- **Platforms:** Android (APK) and iOS

## Features

### Screen 1: Multi-client dashboard
- Selector to switch between all 7 clients
- Client profile: name, constituency, total voters and booths
- KPI cards: voter outreach %, grievances resolved vs pending, sentiment breakdown
- Ward summary with sentiment filter (All / Positive / Neutral / Negative)
- Loading, empty and error (with Retry) states

### Screen 2: Offline-first grievance form
- Fields: citizen name, 10-digit mobile, client, ward, issue category,
  sentiment chips, photo (camera or gallery), notes
- Validation on every field; the ward list depends on the selected client
- Saved to Hive **immediately** with a unique UUID, status `pending`
- Photos are copied into permanent app storage so they survive restarts

### Screen 3: Sync queue and connectivity
- All saved entries with **Pending Sync** / **Synced** badges
- Live online/offline banner (`connectivity_plus`)
- **Sync Now** with progress ("Syncing 2 of 5"), error messages and **Retry**
- Duplicate prevention (see below)

## Architecture

Clean architecture with GetX controllers and bindings:

```
lib/
  core/            constants, validators, formatters, connectivity service, errors
  data/
    models/        ClientModel, WardModel, SentimentModel, GrievanceModel
    datasources/   local JSON, Hive, Dio (remote)
    repositories/  repository implementations
  domain/
    repositories/  abstract repository contracts
  presentation/
    controllers/   GetX controllers (state and logic)
    bindings/      dependency injection
    screens/       Dashboard, Grievance form, Sync queue, main shell
    widgets/       reusable widgets
```

Data flow: `Screen -> Controller -> Repository -> Data source`.
Screens never touch Hive or Dio directly.

## How offline sync works

1. **Save:** the entry is written to Hive with a UUID and status `pending`,
   with no network needed.
2. **Sync Now:** only `pending` entries are uploaded, one by one.
3. An entry is marked `synced` **only after** the server confirms, so a crash
   or a lost connection never loses data.
4. **Retryable errors** (timeout, no connection, 5xx) stop the batch and keep
   the remaining entries pending. **Non-retryable errors** (4xx) fail only
   that entry.

### Duplicate prevention
- Only `pending` entries are sent
- A second tap is ignored while a sync is running
- Each entry is re-read from Hive right before upload and skipped if already synced
- The UUID is sent as an `Idempotency-Key` header, so a real server can ignore repeats

## Tech stack

| Purpose | Package |
|---|---|
| State management, DI, navigation | `get` |
| Local database | `hive`, `hive_flutter` |
| HTTP | `dio` |
| Connectivity | `connectivity_plus` |
| Photo picker | `image_picker` |
| Unique IDs | `uuid` |
| App folder access | `path_provider` |
| Tests | `flutter_test`, `mocktail` |

## Setup

```bash
git clone https://github.com/ShraddhaUmate/constituency_app
cd constituency_app
flutter pub get
flutter run
```

Tested with Flutter 3.47.1 (stable).

## Run the tests

```bash
flutter analyze
flutter test
```

10 tests: validators, sync repository (upload, skip duplicates, keep pending
on failure), model JSON round trip, and the status badge widget.

## Build the APK

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

## Data sources

- **Dashboard data:** local mock JSON (`assets/data/clients.json`) for the
  7 clients and their wards.
- **Sync API:** the free mock API <https://jsonplaceholder.typicode.com>
  (`POST /posts`).

## Known limitations

- JSONPlaceholder returns a success response but **does not store** the data,
  so uploads are verified by the response only.
- **Photos are saved on the device but not uploaded.** The upload sends a
  `hasPhoto` flag. A real backend would receive the image as a multipart upload.
- Dashboard numbers are static mock data and do not change when new
  grievances are synced.

## Demo

Screen recording: https://drive.google.com/file/d/1ub9xCqSz15q7_63n3ANHl-st5xreTHEp/view?usp=share_link
