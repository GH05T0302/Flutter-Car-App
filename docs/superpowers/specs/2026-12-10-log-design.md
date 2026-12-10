# Design: the Log (fuel, charging and running costs)

Date: 2026-12-10 · Status: draft for approval

## Why

I Am A Mechanic is heading for public release on the Play Store. Success means **people keep using it**.
Services happen every 6 to 12 months, so an app that only reminds about services is opened twice a
year and then uninstalled. The Log gives a reason to open the app every week or two: logging a
fill-up or charge, and seeing what each car really costs.

This is the first of three projects, in this order: **Log → Renewals and documents → Play Store launch**.

## Goals

- Log a fill-up, an EV charge or a bill in a few seconds, at the pump.
- One timeline of everything that happened to your cars: fill-ups, charges, bills and services.
- See totals for all cars together and for each car: this month's spend, fuel economy, cost per
  mile (or km), and monthly average.
- Repeating costs (insurance, road tax, finance) are entered once and counted every period.
- Optional receipt photo on any entry.
- Every entry with an odometer reading keeps the car's mileage up to date, so jobs due at a
  mileage remind at the right time.

## Non-goals (for this project)

- Renewal dates and document storage (next project).
- Play Store launch work: package name, privacy policy, first-run screens (third project).
- More than one currency per user.
- Reading receipts automatically (OCR), fuel-price lookups, charts beyond the summary numbers.
- iPhone.

## Anti-goals (would make it a failure even if it works)

- Logging takes long enough that people stop bothering (target: under 10 seconds for a fill-up).
- Numbers that look wrong: a nonsense fuel economy from a single entry, or totals that silently
  miss repeating costs.
- Losing or changing existing service history.
- One user able to see another user's entries or receipt photos.

## Decisions made with the owner

| Topic | Decision |
|---|---|
| Who | Ordinary drivers who find it on the Play Store; the owner uses it first. |
| Where it lives | **Option B:** the History tab becomes **Log**. Four tabs stay. |
| Per-car view | A car picker at the top: "All cars" (combined total with each car's share) or one car (its own numbers). |
| Fuel types | Petrol/diesel in volume **and** EV charging in kWh; plug-in hybrids can log both. |
| Region | Currency, volume unit and economy unit default from the phone's region; changeable in Settings. |
| Receipts | Optional photo on an entry. |
| Repeating costs | Set once, counted automatically every month or year. |
| Approach | **New log table, existing service history kept** (below). |
| Offline | **Online only for now.** With no signal the form keeps what was typed and says "Couldn't save, try again". |

## Approaches considered

1. **New `log_entries` table, existing service history kept (chosen).** Fill-ups, charges and bills
   go in one new table. Services stay in `service_logs`, which gains an optional cost. The Log screen
   merges the two into one timeline. Repeating costs are stored once as rules and counted by the app.
   Chosen because it adds the Log without touching what works and needs nothing running on a server.
2. **Everything in one table.** Services migrate into the new table. Tidiest data, but rewrites a
   working feature and moves existing records. Rejected: risk with no visible gain.
3. **Scheduled repeat entries.** Like 1, but a Supabase scheduled job writes each repeating cost as a
   real entry every period. Rejected: needs a server-side scheduler and creates entries while the app
   is unused.

## The design

### Screens

**Log tab** (replaces History):

```
Log
[ All cars          ▾ ]                     car picker
┌──────────────────────────────┐
│ THIS MONTH          £318.90  │            All cars: total + each car's share
│ 🚗 Honda Accord     £214.60  │            One car: total + economy,
│ ⚡ Mum's Model 3    £104.30  │            cost per mile, monthly average
└──────────────────────────────┘
[All] [Fuel] [Services] [Bills]             filter chips
⛽ Fill-up · Accord    8 Dec · 38.2 L    £54.10
⚡ Home charge · Model 3  7 Dec · 41 kWh £10.25
🔧 Oil change · Accord   5 Dec · on time £69.00
                                   [+ Log]
```

- Newest first, grouped by month. Services show their "on time / late" mark as today.
- The month summary can be stepped back and forward (‹ December ›).
- Tapping an entry opens it for editing; tapping a service lets you add or change its cost.
- Swipe left on an entry to delete it, with Undo (same pattern as jobs).
- Empty state: "Log your first fill-up and I'll start tracking what your car costs."

**Log an entry** (the "+ Log" button; also reachable from a car's card):

```
[Fuel ⛽] [Charge ⚡] [Bill 🧾]
Car        Honda Accord ▾        prefilled: last car used
Date       Today                 prefilled
Total      £ 54.10
Litres     38.2                  shows "£1.42 per litre" as you type
Odometer   99,410 mi             prefilled from the car's current reading
[✓] Filled the tank
Note       Shell, M4             optional
[📷 Add receipt]                  optional
                       [Save]
```

- **Charge:** kWh instead of litres; no "filled the tank" (economy uses all charges).
- **Bill:** category (Insurance, Road tax, Finance, Repairs, Parts, Parking and tolls, Cleaning,
  Other) and a "Repeats" choice: No / Every month / Every year. A repeating bill has an optional end date.
- Only Total and Car are required. Odometer is optional for bills.

**Settings → Display** gains: Currency (from the phone's region), Fuel volume (Litres / UK gallons /
US gallons). The economy unit follows: L/100 km, mpg (UK), mpg (US), and km/kWh or mi/kWh for charging.

**Settings → Repeating costs:** a list of repeating bills to edit or end.

### Data (Supabase migration)

New table `log_entries`, protected by the same "own rows" rule as every other table:

| column | type | notes |
|---|---|---|
| id | uuid | |
| user_id | uuid | default `auth.uid()`, cascade on user delete |
| vehicle_id | uuid | cascade on car delete |
| kind | text | `fuel`, `charge` or `bill` (checked) |
| date | timestamptz | |
| amount | numeric(10,2) | in the user's currency |
| quantity | numeric(8,2) null | **always stored in litres or kWh** |
| odometer | int null | **always stored in km** (like the rest of the app) |
| full_tank | bool | fuel only |
| category | text null | bills only |
| note | text null | |
| receipt_path | text null | path in the receipts photo store |
| repeat_every | text null | `month` or `year` for repeating bills |
| repeat_until | date null | end of a repeating bill |

- `service_logs` gains `cost numeric(10,2) null`.
- Both tables are added to the live-updates publication; the app sorts on its side, as it already
  does, because live inserts arrive unsorted.
- **Receipt photos:** a private storage bucket `receipts`, files at `{user_id}/{entry_id}.jpg`,
  with storage rules that let a user read and write only their own folder. Photos are shrunk to
  about 1600 px JPEG before upload.

### Calculations (all in the app)

- **Repeating bills** are one row with `repeat_every`. When working out any period's totals, the app
  counts each occurrence from the entry's date until `repeat_until` (or today). Occurrences appear in
  the timeline marked "repeats monthly", but only the original row exists.
- **Fuel economy:** full-tank to full-tank. For two consecutive full fills, economy = litres added
  after the first, up to and including the second ÷ km between them. Shown only once two full fills
  exist. Charging: kWh ÷ km between charges that have an odometer reading.
- **Cost per mile/km:** all costs in the last 12 months ÷ distance covered in that time (first to
  last odometer reading in the window). Hidden until there are two readings at least 100 km apart.
- **Monthly average:** last 12 months ÷ months the car has been in the app (at most 12).
- **Odometer:** saving an entry with a reading higher than the car's current mileage updates the
  car. A lower reading is saved on the entry but never lowers the car.

### Fits with what exists

- History screen code moves into the Log; its car filter becomes the car picker.
- Export my data includes log entries and receipt file names.
- **Delete account must delete the user's receipt photos first** (through the storage API; the
  database function can't remove stored files), then call `delete_user()` as today.
- Deleting an entry deletes its photo.
- New package: `image_picker` for camera and gallery.

### Testing

- Unit tests: economy (full-to-full, partial fills, missing odometer), repeating-bill counting across
  months and years, cost per mile, unit conversions (litres, UK and US gallons, kWh).
- Screenshot tests: Log (all cars, one car, empty), log-an-entry form (fuel, charge, bill).
- On the emulator: log fill-ups, see economy appear after the second full fill, a repeating bill
  counted in the next month, a receipt photo, delete account removes photos.

## Calls made while writing this (check these)

- **Service costs are added by tapping the service in the Log**, not by a prompt when marking a job
  done. Marking done stays a one-swipe action. (Earlier I suggested a prompt; this keeps swipes fast.)
- **Plug-in hybrids show fuel and charging economy separately**, never blended into one number.
- **Changing a repeating bill's amount applies from the next payment:** the old rule gets an end
  date and a new rule starts, so past months keep their real totals.
- A repeating bill starting on the 29th to 31st falls on the last day of shorter months.
- **Changing currency in Settings relabels amounts; it doesn't convert them.** One currency per user.

## Left to the builder

Exact widget structure, file names inside `lib/features/log/`, how the month summary steps
between months, and the photo compression library, as long as no other new package is added.
