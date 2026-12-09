# 🏎️ Flutter Car App

A Flutter application for tracking vehicles, logging maintenance services, and managing upcoming service reminders.

## ✨ Features
- **Vehicle Profile Management:** Add, edit, remove, and track multiple vehicles.
- **Service Logging:** Keep track of completed service logs and maintenance history.
- **Maintenance Reminders:** Tasks with due dates/mileage and local notifications before they are due.
- **Real-Time Data Sync:** Supabase Realtime streams.
- **Theme Support:** Dark/Light modes.

## 📱 Tech Stack
- **Framework:** Flutter (Dart)
- **Backend:** Supabase (Auth, Postgres with row-level security, Realtime)
- **State Management:** Provider
- **Local Utilities:** `flutter_local_notifications`, `timezone`

## 🗂 Structure
```
lib/core/      Supabase client, toast, shared widgets
lib/features/  auth, vehicles, maintenance, service_history, reminders, settings, dashboard
               (each: model, repository, provider, screens)
supabase/      SQL migrations
```

## 🚀 Getting Started
1. Install Flutter and run `flutter pub get` (Windows needs Developer Mode on).
2. In your Supabase project's SQL editor, run `supabase/migrations/20261209000000_init.sql`.
3. Optional: point at another project with
   `flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_KEY=...`
   (defaults live in `lib/core/supabase.dart`; use the publishable key, never `service_role`).
4. Run `flutter run`.

Supabase email confirmation is on by default: confirm new accounts by email, or disable it under Authentication > Providers > Email while developing.
