<div align="center">

<img src="assets/brand/mark.png" width="96" alt="I Am A Mechanic logo">

# I Am A Mechanic

**Your car's upkeep, kept like a brochure page.**
Keep track of your cars, book their services, and get a nudge before anything's due.

![Flutter](https://img.shields.io/badge/Flutter-Dart-02569B?logo=flutter&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-Postgres-3ECF8E?logo=supabase&logoColor=white)
![Android](https://img.shields.io/badge/Android-ready-3DDC84?logo=android&logoColor=white)
![Themes](https://img.shields.io/badge/themes-4%20%C3%97%20light%20%26%20dark-15171A)

[What it does](#-what-it-does) · [Take a tour](#-take-a-tour) · [Run it yourself](#-run-it-yourself) · [FAQ](#-faq) · [Get help](https://github.com/GH05T0302/Flutter-Car-App/issues)

<img src="docs/screenshots/home-light.png" width="260" alt="Home: the next job on its car's painted card">
&nbsp;&nbsp;
<img src="docs/screenshots/home-dark.png" width="260" alt="Home in dark mode">

</div>

---

## 👋 What it does

Each car gets its own page, like a page in a car brochure: its next job set big on a card in the car's own paint, with everything else that's coming up underneath. It keeps track of services, renewals and running costs, and reminds you before anything's due.

| | |
|---|---|
| 🚗 **Your cars** | Type in a VIN and the app fills in the rest, or pick the make and model from a list. Add a nickname so you know which is which. |
| 🔧 **Your jobs** | Book an oil change, brake check or anything else by date and odometer reading. |
| 👉 **Swipe it done** | Swipe a job right when it's done, or left to push it back a week. Changed your mind? Tap Undo. |
| 📅 **Renewals** | MOT, insurance, road tax, your licence: everything with an expiry date, with a photo of the certificate. Mark one renewed and the date rolls on, and the cost goes in the Log. |
| 🔔 **Reminders** | Get a notification a day, a week or two weeks before a job or renewal, at the time you pick. Once a month the app asks for your mileage, unless you logged it lately. |
| 🧾 **The Log** | Fill-ups, charging and bills like insurance in one place, with what each car costs a month, per mile and per gallon. Add a photo of the receipt if you like. |
| 📖 **History** | Every finished job lands in the Log too, marked on time or late, with what it cost. |
| 🎨 **Your look** | Four themes (Showroom, Stone, Glacier, Midnight), each in light or dark, and a paint of your choice for every car. |
| ⚙️ **Your way** | Kilometres or miles, litres or gallons, your currency and the date format you're used to. |

## 📸 Take a tour

<details open>
<summary><b>Home</b>: what's due next</summary>
<br>
The most urgent job sits on a card in its car's paint, with the days left set large. When it's late the card says so in words. Mark it done or snooze it right there. Below it, <i>Coming up</i> lists the next jobs and renewals.
<br><br>
<img src="docs/screenshots/home-light.png" width="260" alt="Home screen">
</details>

<details>
<summary><b>Schedule</b>: everything you've booked</summary>
<br>
Jobs are grouped into <i>Overdue</i>, <i>This week</i> and <i>Later</i>. Swipe right to mark one done, left to snooze it, or tap ⋮ for more.
<br><br>
<img src="docs/screenshots/schedule-light.png" width="260" alt="Schedule screen">
</details>

<details>
<summary><b>Cars</b>: each one in its own paint</summary>
<br>
Every car shows its year, odometer and booked jobs like a spec sheet, with its paint beside the name. Open a car to pick a different paint from six: Abyss Blue, Moss, Graphite, Glacier, Aubergine and Bronze.
<br><br>
<img src="docs/screenshots/cars-light.png" width="260" alt="Cars screen"> <img src="docs/screenshots/editcar-light-paint.png" width="260" alt="Choosing a car's paint">
</details>

<details>
<summary><b>Add a car</b>: let the VIN do the typing</summary>
<br>
Enter a 17-character VIN and tap <i>Look up</i>. The year, make, model, trim, engine, fuel and gearbox fill themselves in. No VIN handy? Start typing the make and model and pick from the suggestions.
<br><br>
<img src="docs/screenshots/addcar-light.png" width="260" alt="Add a car screen">
</details>

<details>
<summary><b>Log</b>: what your car really costs</summary>
<br>
Tap <i>Log</i> after a fill-up, a charge or a bill. Bills like insurance can repeat every month or year, so you enter them once. Pick a car to see its fuel economy, cost per mile and monthly average.
<br><br>
<img src="docs/screenshots/log-light.png" width="260" alt="Log screen"> <img src="docs/screenshots/logfuel-light.png" width="260" alt="Logging a fill-up">
</details>

<details>
<summary><b>Renewals</b>: never miss an expiry date</summary>
<br>
Add your MOT, insurance, road tax or licence and when it runs out. When you renew, tap <i>Renewed</i>: the date moves on a year (or ten, for a licence), and what you paid goes straight into the Log.
<br><br>
<img src="docs/screenshots/renewals-light.png" width="260" alt="Renewals screen"> <img src="docs/screenshots/renewalform-light.png" width="260" alt="Adding a renewal">
</details>

<details>
<summary><b>Settings</b>: make it yours</summary>
<br>
Choose when you're reminded, pick one of four themes and whether it's light, dark or follows your phone, switch units, export your data, or delete your account.
<br><br>
<img src="docs/screenshots/settings-light.png" width="260" alt="Settings screen"> <img src="docs/screenshots/settings-midnight-dark.png" width="260" alt="Settings in the Midnight theme, dark">
<br><br>
<img src="docs/screenshots/home-stone-light.png" width="260" alt="Home in the Stone theme"> <img src="docs/screenshots/home-midnight-dark.png" width="260" alt="Home in the Midnight theme, dark">
</details>

## 🚀 Run it yourself

You'll need [Flutter](https://docs.flutter.dev/get-started/install) and a free [Supabase](https://supabase.com) project.

- [ ] **1. Get the code**
  ```bash
  git clone https://github.com/GH05T0302/Flutter-Car-App.git
  cd Flutter-Car-App
  flutter pub get
  ```
  On Windows, turn on Developer Mode first. If you can't, see <i>Building an APK</i> below.

- [ ] **2. Set up the database.** In your Supabase project's SQL editor, run each file in [`supabase/migrations/`](supabase/migrations) in order.

- [ ] **3. Point the app at your project**
  ```bash
  flutter run --dart-define=SUPABASE_URL=https://YOUR-PROJECT.supabase.co --dart-define=SUPABASE_KEY=YOUR-PUBLISHABLE-KEY
  ```
  Without these it uses the defaults in [`lib/core/supabase.dart`](lib/core/supabase.dart).

> [!IMPORTANT]
> Use your project's **publishable (anon) key**. Never put the `service_role` key in the app: it bypasses all security rules.

> [!TIP]
> Supabase asks new users to confirm their email. While you're developing, you can switch that off under **Authentication → Providers → Email**.

<details>
<summary>🧪 <b>Running the tests</b></summary>
<br>

```bash
flutter analyze
flutter test
```

The screenshot tests save every main screen, in light and dark, to `build/screens/`. Handy for checking a design change at a glance.

The database's row-level security has its own tests. With Docker Desktop running:

```powershell
.\tool\test_db.ps1
```

It applies every migration to a throwaway local Supabase Postgres and checks that one user can't read, change, delete or point at another user's rows and photos. The hosted project is never touched.
</details>

<details>
<summary>📦 <b>Building an APK</b></summary>
<br>

```bash
flutter build apk --debug
```

You'll find it at `build/app/outputs/flutter-apk/app-debug.apk`. There's no CI, so run the tests before you push.

**Can't turn on Developer Mode?** On a managed Windows laptop, `flutter build apk` stops and asks for Developer Mode. You can build with Gradle directly instead. In PowerShell, from the project folder:

```powershell
C:\src\flutter\bin\dart.bat pub get
$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'
.\android\gradlew.bat -p android assembleDebug
```

Change the paths if Flutter or Android Studio are installed somewhere else. The first build takes several minutes; the APK ends up in the same place.

To install it on a phone or emulator:

```powershell
adb install -r build\app\outputs\flutter-apk\app-debug.apk
```

If you get `INSTALL_FAILED_UPDATE_INCOMPATIBLE`, the installed copy was signed on another machine. Uninstall it first with `adb uninstall com.example.ggt_assignment`.
</details>

<details>
<summary>🗂️ <b>How the code is organised</b></summary>
<br>

```
lib/core/       Supabase client, theme, formatting, shared widgets
lib/features/   auth, vehicles, maintenance, service_history, log, renewals, reminders, settings, dashboard
                (each has its own model, repository, provider and screens)
supabase/       database migrations
test/           unit tests and screenshot tests
```

```mermaid
flowchart LR
  UI[Screens] --> P[Providers]
  P --> R[Repositories]
  R <--> S[(Supabase)]
  P --> N[Local notifications]
```

[`DESIGN.md`](DESIGN.md) explains the look and feel, and [`PRODUCT.md`](PRODUCT.md) what the app is for.
</details>

## ❓ FAQ

<details>
<summary><b>My car isn't in the list.</b></summary>
<br>
Just type it in: every field accepts free text. The suggestions come from the US government's free <a href="https://vpic.nhtsa.dot.gov/api/">NHTSA vPIC</a> database, which uses US model names. A Honda Jazz, for example, is listed as "Fit".
</details>

<details>
<summary><b>The VIN lookup didn't find my car.</b></summary>
<br>
The lookup only works for standard 17-character VINs. Shorter chassis numbers, common on Japanese imports, are saved exactly as you type them. Fill in the rest yourself.
</details>

<details>
<summary><b>Can I use miles?</b></summary>
<br>
Yes. Switch to miles in Settings. Everything is stored in kilometres behind the scenes, so you can switch back and forth without losing anything.
</details>

<details>
<summary><b>Where's my data kept?</b></summary>
<br>
Your cars and jobs are stored in Supabase, and each account can only see its own. Your settings stay on your phone. You can export everything from Settings, or delete your account and all its data.
</details>

<details>
<summary><b>I'm not getting reminders.</b></summary>
<br>
Check that <i>Job and renewal alerts</i> is on in Settings and that notifications are allowed for the app in your phone's settings. Reminders are only set for jobs with a future due date.
</details>

---

<div align="center">

Found a bug or have an idea? [Open an issue](https://github.com/GH05T0302/Flutter-Car-App/issues). 🔧

</div>
