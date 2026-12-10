# Architecture

Measured from `lib/` on main at 4d26acc (2026-12-10): 6,163 lines of Dart across 51 files, nine features and one shared `core`.

## The layers

Each feature keeps its own model, repository, provider and screens. Providers are `ChangeNotifier`s handed out by `MultiProvider` in `main.dart`. Repositories are the only layer meant to talk to Supabase.

```mermaid
flowchart TB
  subgraph App["main.dart"]
    MP[MultiProvider + MaterialApp<br/>theme from SettingsProvider]
  end

  subgraph UI["Screens"]
    Dash[Dashboard<br/>Home · tabs · lead card]
    Cars[Cars · car form · odometer sheet]
    Sched[Schedule · job form]
    Log[Log · log entry · repeating costs]
    Ren[Renewals · renewal form · renew sheet]
    Set[Settings · profile · account tools]
    Auth[Login · sign up · change password]
  end

  subgraph State["Providers"]
    VP[VehicleProvider]
    MPv[MaintenanceProvider]
    SP[ServiceProvider]
    LP[LogProvider]
    RP[RenewalProvider]
    RemP[ReminderProvider]
    SetP[SettingsProvider]
    AP[AuthProvider]
  end

  subgraph Data["Repositories"]
    VR[vehicle_repository]
    MR[maintenance_repository]
    SR[service_repository]
    LR[log_repository]
    RR[renewal_repository]
    PR[profile_repository]
    RS[receipt_store]
    AS[auth_service]
  end

  subgraph Ext["Outside the app"]
    DB[(Supabase Postgres<br/>row-level security)]
    ST[(Supabase Storage<br/>private documents bucket)]
    SA[Supabase Auth]
    VPIC[NHTSA vPIC API]
    NOTIF[Local notifications]
    PREFS[shared_preferences]
  end

  MP --> UI
  Dash & Cars & Sched & Log & Ren & Set --> State
  Auth --> AP
  VP --> VR
  MPv --> MR
  SP --> SR
  LP --> LR
  RP --> RR
  AP --> AS
  VR & MR & SR & LR & RR & PR --> DB
  RS --> ST
  AS --> SA
  Cars -. VIN lookup .-> VPIC
  RemP --> NOTIF
  SetP --> PREFS
```

## How the features depend on each other

Counts are import lines from one feature into another (`core` left out). Every link runs one way: `test/architecture_test.dart` fails if a cycle appears.

```mermaid
flowchart LR
  dashboard -->|6| vehicles
  dashboard -->|5| maintenance
  dashboard -->|3| renewals
  dashboard -->|2| log
  dashboard --> reminders & settings
  settings -->|5| auth
  settings -->|3| log
  settings --> maintenance & renewals & service_history & vehicles
  reminders -->|3| maintenance
  reminders -->|2| renewals
  renewals -->|8| log
  renewals -->|2| vehicles
  log -->|4| vehicles
  log -->|3| service_history
  maintenance -->|2| vehicles
```

## Diagnosis

Overall the shape is sound: feature folders, one provider per feature, repositories in front of Supabase, and pure logic (`log_math`, `notification_plan`) kept apart and unit-tested. Nothing below is urgent. These are the places where the stated layering was broken, most important first. All seven findings are fixed, and `test/architecture_test.dart` now fails if any of them comes back.

| # | Finding | Where | Why it matters | Suggested fix |
|---|---|---|---|---|
| 1 | ✅ **Fixed.** **`core` depends on features.** The shared widget layer imports a feature model and a feature provider. | `core/widgets/lead_card.dart` imports `maintenance_task.dart` and `settings_provider.dart` | `core` is meant to sit underneath every feature. This creates core ↔ maintenance and core ↔ settings cycles, so `core` can't be reused or tested on its own. | Done: `lead_card.dart` moved to `features/dashboard/`, and `paintFor` moved next to the paint setting in `settings_provider.dart`. |
| 2 | ✅ **Fixed.** **A feature imports `main.dart`.** | `reminders/reminder_provider.dart` reads the global `flutterLocalNotificationsPlugin` from `main.dart` | This makes a main ↔ reminders cycle. It also makes the provider awkward to test (tests must import the app's entry point). | Done: the plugin instance lives in `core/notifications.dart`; `main.dart` still initialises it. |
| 3 | ✅ **Fixed.** **Screens call Supabase directly.** | `auth/change_password_screen.dart` (`db.auth.signInWithPassword`, `updateUser`), `auth/sign_up_screen.dart` (`currentSession`), `settings/profile_screen.dart` (`currentUser.email`), `settings/account_tools.dart` (`db.rpc('delete_user')`) | Repositories are the only layer that should know about Supabase. These four screens can't be widget-tested without a live client, and account deletion, the most destructive call in the app, sits in UI code. | Done: `AuthService` gained `changePassword`, `hasSession` and `deleteAccount`; the profile screen reads the email from `AuthProvider`. |
| 4 | ✅ **Fixed.** **Features form a mesh, with two-way links.** | renewals ↔ log, vehicles ↔ log, vehicles ↔ maintenance, vehicles ↔ settings | Most links are real product rules (renewing writes a cost to the Log; a car's jobs are deleted with it). But because they went both ways, no feature could change in isolation, and the import graph had cycles. | Done, keeping every rule: `SettingsProvider` (app-wide preferences every feature reads) moved to `core/settings_provider.dart`; the Cars tab, which combines cars, jobs and Log costs, moved to `features/dashboard/`; `runAction` moved to `core/toast.dart`; and the Log tells renewals about a bill's price change through `LogProvider.onBillReplaced`, which `main.dart` connects to `RenewalProvider.relinkBill`. |
| 5 | ✅ **Fixed.** **Models import the Supabase file for date helpers.** | `log_entry.dart`, `maintenance_task.dart`, `service_log.dart` import `core/supabase.dart` only for `readDate` / `writeDate` | Minor. It drags the Supabase package into plain data classes. | Done: `readDate` / `writeDate` live in `core/format.dart`, and only repositories, services, providers and the receipt store may import Supabase. |
| 6 | ✅ **Fixed.** **Repositories weren't tested against the database.** | `test/` covers models, logic, providers (with fakes) and screens | Row-level security and the migrations are the real security boundary, and nothing in the repo exercised them. The new tests found a real gap: foreign keys skip row-level security, so a user could attach jobs, history, Log costs or renewals to another user's car, or link a renewal to another user's bill. | Done: `tool/test_db.ps1` runs `supabase/tests/rls_test.sql` (43 checks) against a throwaway local Supabase Postgres. Migration `20261213000000_same_owner_references.sql` closes the gap by including `user_id` in each of those keys. |
| 7 | ✅ **Fixed.** **Four screens are over 370 lines.** | `log_screen` 421, `log_entry_screen` 412, `vehicle_form_screen` 392, `settings_screen` 372 | Not a problem yet, but these are where changes are slowest to review. | Done: helper widgets moved into `part` files (`log_tiles`, `log_entry_fields`, `vehicle_form_fields`, `settings_widgets`). The screens are now 215, 370, 279 and 246 lines, and their screenshots are pixel-identical. |

Storage bucket size and type limits are enforced by Supabase's storage service, not Postgres, so the local tests don't cover them. Not checked: runtime performance, and the Android project beyond resources.
