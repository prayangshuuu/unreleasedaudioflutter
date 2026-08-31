# UnreleasedAudio — Mobile & Desktop App

The official Flutter client for [UnreleasedAudio](https://unreleasedaudio.com) — a
premium music distribution and label-management platform. It talks to the
UnreleasedAudio Laravel REST API (Sanctum bearer tokens) and runs on Android,
iOS, web, macOS, Windows, and Linux from a single codebase.

## Configuration

The app points at the production API by default:

```
https://unreleasedaudio.com/api/v1
```

Override the base URL at build/run time with a dart-define, e.g. for local
development against a Laravel instance:

```bash
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
```

## Getting Started

```bash
flutter pub get
flutter run          # pick a device/emulator
flutter analyze      # static analysis
flutter test         # unit/widget tests
```

## Project Layout

- `lib/core/` — API client, auth, routing, theme, shared widgets.
- `lib/features/` — feature modules (releases, tracks, artists, labels,
  financial, smart links, tickets, webhooks, admin, etc.), each with its own
  models, repository, and screens mirroring the REST API resources.
- `lib/main.dart` — app entry point.

## Learn More

- [Flutter documentation](https://docs.flutter.dev/)
