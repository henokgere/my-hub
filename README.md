# my-hub

A minimal Flutter app that stores journals, jobs applied (with status), and scholarships applied (with status) using local persistence (shared_preferences).

Prerequisites
- Flutter SDK (stable) installed

Run

```bash
flutter pub get
flutter run
```

What I built
- Splash screen that shows 2 seconds then opens the Home screen
- Journals: 3 numeric journals you can edit and save
- Jobs: add/edit/delete jobs with title, company, status
- Scholarships: add/edit/delete scholarships with title, provider, status

Notes
- This is a simple local-only prototype using shared_preferences. For larger data, consider sqflite or hive.
