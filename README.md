# I Am A Mechanic

Track your cars, book their services, and get reminded before each one is due.
A Flutter app for Android, backed by Supabase.

<p>
  <img src="docs/screenshots/home-light.png" width="180" alt="Home: the next service shown as a windscreen sticker">
  <img src="docs/screenshots/home-dark.png" width="180" alt="Home in dark mode">
  <img src="docs/screenshots/schedule-light.png" width="180" alt="Schedule grouped into overdue, this week and later">
  <img src="docs/screenshots/addcar-light.png" width="180" alt="Add a car form with VIN lookup">
  <img src="docs/screenshots/settings-light.png" width="180" alt="Settings">
</p>

## Features

- **Next service at a glance.** Home shows the most urgent job as a windscreen service sticker, coloured by how soon it's due.
- **Cars.** Add a car by VIN or by picking the make and model, with trim, engine, fuel, gearbox, plate, colour and a nickname.
- **Jobs.** Book a job by date and odometer reading. Swipe right to mark it done, left to snooze it a week; both can be undone.
- **History.** Finished jobs move to a service log, marked on time or late.
- **Reminders.** A local notification 1 day, 1 week or 2 weeks before each job, at the time you choose.
- **Settings.** Light, dark or system theme; kilometres or miles; date format; export your data; delete your account.

Car makes, models and VIN decoding come from the free [NHTSA vPIC](https://vpic.nhtsa.dot.gov/api/) database. It uses US model names (a Honda Jazz is listed as "Fit") and only decodes 17-character VINs, so every field also accepts free text.

## Tech stack

- Flutter (Dart), Material 3, Provider
- Supabase: Auth, Postgres with row-level security, Realtime
- `flutter_local_notifications` + `timezone` for reminders
- `shared_preferences` for settings, which stay on the phone

## Project structure

```
lib/core/       Supabase client, theme, formatting, shared widgets
lib/features/   auth, vehicles, maintenance, service_history, reminders, settings, dashboard
                (each has its model, repository, provider and screens)
supabase/       SQL migrations
test/           unit tests and screenshot tests
```

`DESIGN.md` describes the visual design and `PRODUCT.md` the product intent.

## Getting started

1. Install Flutter and run `flutter pub get`. On Windows, turn on Developer Mode.
2. In your Supabase project's SQL editor, run each file in `supabase/migrations/` in order.
3. Run the app:
   ```
   flutter run
   ```
   The default project is set in `lib/core/supabase.dart`. To use another, pass
   `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_KEY=...`.
   Use the publishable (anon) key, never the `service_role` key.

Supabase asks new users to confirm their email by default. While developing you can turn this off under Authentication > Providers > Email.

## Tests

```
flutter analyze
flutter test
```

The screenshot tests write PNGs of the main screens, in light and dark, to `build/screens/`.

## Building an APK

```
flutter build apk --debug
```

The APK is written to `build/app/outputs/flutter-apk/app-debug.apk`. There is no CI, so run the tests before pushing.
