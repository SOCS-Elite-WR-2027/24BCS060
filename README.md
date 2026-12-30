# ClassConnect

> Parent–teacher communication mobile app built with Flutter, based on `Common-Template`.

**ClassConnect** brings school updates into one organised place for teachers and parents — replacing scattered WhatsApp groups with a hub for homework, notices, attendance, progress remarks, messages, and meeting requests. The current MVP runs entirely on local demonstration data, with no backend or login required.

## Highlights

| Feature | Description |
| --- | --- |
| **Role-based views** | Switch between Teacher and Parent dashboards with a 5-tab Material 3 navigation bar (Home, Updates, Attendance, Messages, Profile). |
| **Updates hub** | Homework & assignments, school/class notices with categories and pinned items, and subject-wise progress remarks. |
| **Attendance** | Teachers mark daily attendance; parents view their child's attendance status and summary. |
| **Messaging & meetings** | Structured teacher–parent conversations plus meeting requests with pending/approved/declined/rescheduled states. |
| **Language preferences** | Choose a preferred reading language with demo translation badges on translated content. |
| **Light & dark themes** | Material 3 themes with System / Light / Dark mode selection. |
| **Offline-first demo data** | Ships with fictional demonstration records so every screen works immediately without a backend or login. |

## Screenshots

Development screenshots are captured to [`assets/screenshots/`](assets/screenshots/) as milestones are completed.

## Project Structure

```text
.
├── Source-Code/      # Flutter application (run all flutter commands from here)
│   └── lib/
│       ├── models/   # Data models
│       ├── data/     # Fictional seed data
│       ├── services/ # Local storage & demo translation services
│       ├── state/    # AppState (ChangeNotifier)
│       ├── theme/    # Material 3 light/dark themes
│       ├── widgets/  # Shared widgets & navigation shell
│       └── screens/  # Role dashboards and feature screens
├── setup/            # Agent config, commit workflow and template scaffolding
├── assets/           # Screenshots for documentation
├── apk/              # Release build artifacts (generated)
├── IMPLEMENTATION_PLAN.md
├── CHANGELOG.md
└── PROMPT.md
```

## Getting Started

### Option A — GitHub Codespaces

Open this repository in a Codespace. `postCreateCommand` runs `.devcontainer/setup-flutter.sh`, which installs the Flutter SDK and enables Flutter Web on port `8080`.

### Option B — Local machine

Requires Flutter (stable, with Web enabled) and Dart:

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080   # browser preview
flutter run                              # connected Android device / emulator
```

To build a release APK:

```powershell
cd Source-Code
flutter build apk --release
```

## Documentation

- [Implementation Plan](IMPLEMENTATION_PLAN.md) — goals, screens, data model, milestones M1–M6 and verification plan
- [Changelog](CHANGELOG.md) — commit-by-commit progression
- [Build Prompt](PROMPT.md) — reusable five-step workflow for new apps from this template
- [Source-Code README](Source-Code/README.md) — Flutter commands
- [APK README](apk/README.md) — release build instructions

## Notes

- All student, teacher, and parent records are **fictional demonstration data**; there is no authentication or external API dependency.
- `android/local.properties` and build outputs are ignored and must never be committed.
