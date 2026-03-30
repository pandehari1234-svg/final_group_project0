# Smart Meeting Assistant

Smart Meeting Assistant is a privacy-first, offline-first Flutter mobile app designed for a university capstone project.

It automates silent/vibrate switching based on schedules, supports recurring events, provides pre-meeting reminders, displays world clocks, offers multilingual UI, and stores all data locally.

## Core Goals Covered

1. Automatic silent/vibrate mode switching from user schedules.
2. World clocks for major cities.
3. Multilingual UI: English + Spanish.
4. Local-only data storage using JSON and SharedPreferences.
5. Configurable pre-meeting notifications.

## Advanced Features Included

- Recurrence types: one-time, daily, weekdays, weekends, custom days.
- Profiles: Study, Work, Sleep, Meeting + user-created profiles.
- Conflict detection for overlapping schedules.
- Quick actions:
	- Silence for 30 minutes
	- Vibrate for 1 hour
	- Apply mode until next meeting
- Home dashboard:
	- Meeting countdown timer
	- Next scheduled silence card
	- Local smart suggestions from saved schedules only
- Weekly calendar-style schedule view.
- Privacy and security tools:
	- App lock (PIN/biometric fallback)
	- Export/import schedules as local JSON
	- Permission status dashboard
	- Privacy mode and on-device data statement

## Phase 9 Enhancements

- Managed quick actions now include internal expiry tracking:
	- Silence for 30 minutes
	- Vibrate for 1 hour
	- Silence until next meeting start
- Home dashboard now shows active quick-action timer status.
- Permission UX improvements:
	- Request essential permissions directly in-app
	- Open system settings from privacy screen
- Notification initialization now requests permissions on Android/iOS where supported.
- Recurrence engine hardening:
	- Custom recurrence with empty day list no longer generates accidental events
	- Conflict detection de-duplicates pair output
- Expanded test coverage:
	- Recurrence behavior
	- Overnight schedule handling
	- Conflict detection
	- Next occurrence selection
	- Smart suggestions behavior

## Architecture

Clean modular architecture:

- Presentation layer: screens + widgets
- Business logic layer: app_controller + schedule/notification/security logic
- Data layer: local storage + JSON import/export models

Folder layout:

- lib/models
- lib/services
- lib/screens
- lib/widgets
- lib/utils
- lib/l10n

## Dependencies

Key packages:

- provider
- shared_preferences
- flutter_local_notifications
- intl
- local_auth
- permission_handler
- sound_mode
- timezone
- path_provider
- file_picker

## Build and Run Order

1. Ensure Flutter SDK is installed and `flutter doctor` passes.
2. From project root run:
	 - `flutter pub get`
3. Run the app:
	 - `flutter run`
4. For Android physical device mode automation:
	 - Grant Notification Policy / DND access when prompted.

## Development Setup

1. Clone repository.
2. Open in VS Code / Android Studio.
3. Run `flutter pub get`.
4. Run `flutter analyze`.
5. Run tests with `flutter test`.
6. Launch using `flutter run` on Android/iOS emulator or device.

## Testing Plan (Suggested)

Unit tests:

1. Recurrence expansion logic for all recurrence types.
2. Overlap/conflict detector with edge-time cases.
3. Next event calculation for mixed schedules.
4. Smart suggestion generation consistency.

Widget tests:

1. Home dashboard countdown and cards render.
2. Schedule creation form saves valid schedule.
3. Localization toggles UI language labels.

Integration/manual tests:

1. Notification appears X minutes before event.
2. Mode switch applies at schedule start.
3. Quick actions apply correct mode.
4. Export then import restores identical data.
5. Lock screen rejects wrong PIN and accepts correct unlock.

## Dummy Demo Data

Seed data is auto-created on first launch:

- Profiles: Study, Work, Sleep, Meeting
- Example schedules:
	- Morning Class (weekdays)
	- Capstone Standup (Mon/Wed/Fri)

Example backup JSON file:

- assets/sample/demo_backup.json

## Privacy Statement

This app is designed to be fully local-first:

- No Firebase
- No backend
- No cloud sync
- No analytics
- No network APIs

All schedules, profiles, and settings remain on the device.

## Assumptions

1. Automatic sound mode switching works best on Android devices where DND policy permissions are granted.
2. iOS/desktop environments may restrict direct sound mode control; app provides fallback behavior and still maintains schedule/reminder logic.
3. World clock offsets are static UTC offsets (lightweight offline approach).
4. App lock uses local PIN storage and optional biometric authentication APIs provided by device OS.

## Capstone Notes

This project is intentionally structured for assessment:

- Modular and maintainable code
- Separation of concerns
- Clear offline privacy-first architecture
- Feature set aligned to real meeting/workflow use cases
