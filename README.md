# TempoFlow — Work & Time Manager

TempoFlow is a modern, offline-first Flutter Android mobile app for personal productivity, task management, scheduling, and focus tracking.

## Features

- **Tasks & To-Do Manager**: Create, edit, duplicate, swipe-to-complete, and swipe-to-delete (with Undo) tasks with titles, notes, priorities (`High`, `Medium`, `Low`), categories, due dates/times, estimated durations, recurrence (`Daily`, `Weekdays`, `Weekly`), and interactive subtasks.
- **Schedule & Focus Timer**: 7-day interactive schedule strip, chronological day agenda (`Morning`, `Afternoon`, `Evening`, `Anytime`), and a built-in Pomodoro countdown & stopwatch timer linked directly to tasks.
- **Insights Dashboard**: 2×2 KPI summary cards, 7-day activity bar chart (Tasks vs Focus Minutes toggle), priority mix bar, category breakdown, and recent focus session log.
- **Light & Dark Themes**: Modern Indigo & Emerald Material 3 palette with instant System / Light / Dark mode switching.
- **Categories & Local Data**: Add/remove custom categories with custom icons & colors, export/import JSON backups, and clear/reset data locally on device (`SharedPreferences`).

## Tech Stack

- Flutter 3.50 / Dart 3.14 (`material_ui`)
- State management: `ChangeNotifier` (`AppController`)
- Local persistence: `shared_preferences`
- Date formatting: `intl`

## Build Instructions

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

The release APK is generated at `build/app/outputs/flutter-apk/app-release.apk`.
