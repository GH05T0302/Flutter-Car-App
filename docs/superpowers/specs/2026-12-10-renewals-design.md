# Design: Renewals (with documents and the odometer check-in)

Date: 2026-12-10 · Status: draft for approval

## Why

I Am A Mechanic is heading for public release on the Play Store, and success means **people keep
using it**. Services come round once or twice a year. Renewals give drivers another real reason to
trust the app between services: MOT, insurance and road tax lapse quietly, and a lapsed one costs
money or makes the car illegal to drive. The app should warn ahead of time, make "I've renewed it" a
one-tap job that keeps the Log's costs right, and keep the certificate to hand.

This is the second of three projects: **Log (done) → Renewals → Play Store launch**.

## Goals

- Track anything with an expiry date: MOT or the local roadworthiness test, insurance, road tax,
  driving licence, breakdown cover, warranty, parking permit, and names the user types.
- A reminder before each one is due, using the same lead time and hour as job reminders.
- **Renewed** in one step: the due date moves to the next period, and the app asks the new price,
  then adds a one-off bill to the Log or updates the matching repeating bill from the renewal date.
- An optional photo of the certificate or policy on each renewal, private to its owner.
- A monthly "What's the odometer now?" notification. Tapping it opens a single field; saving it
  updates the car's mileage.

## Non-goals (this project)

- PDF documents (photos only).
- Fetching due dates from government services (MOT history lookups and the like).
- More than one document per renewal.
- Play Store launch work.
- Offline use.

## Anti-goals

- Entering the same insurance twice: once as a renewal, again as a bill.
- A reminder that silently never fires, or job and renewal reminders cancelling each other.
- Losing or changing existing jobs, service history or Log entries.
- One user able to see another user's renewals or document photos.
- A nag: the odometer check-in must be easy to ignore and easy to turn off.

## Decisions made with the owner

| Topic | Decision |
|---|---|
| What's tracked | MOT/roadworthiness, insurance, road tax, licence and others (anything with an expiry). |
| When due | Remind ahead of time; **Renewed** rolls it on to the next date and asks the new price. |
| Money side | **Ask the new price** on Renewed: add a one-off bill, or update the repeating bill's price from the renewal date, so the Log stays right without double entry. |
| Documents | **Optional photo**, stored privately like receipts. |
| Odometer | **Monthly nudge**: a notification; one tap opens a single-field update. |
| Where | **Its own tab**: a fifth tab, "Renewals". |
| Personal renewals' cost | **Not logged.** Renewed skips the price for a renewal with no car. |
| Approach | **A: a new renewals table** (below). |

## Approaches considered

1. **A new `renewals` table (chosen).** Its own model, repository, provider, tab and form. Reminders,
   photos and the price change reuse existing code. Most new code, but nothing existing changes shape.
2. **Renewals as a kind of job.** Jobs need a car and a mileage, and marking one done writes service
   history. Every exception would leak into job code. Rejected.
3. **Renewals as bills in the Log.** The Log records what was paid; renewals are deadlines to come.
   Mixing them muddles totals. Rejected.

## How it works

### Data

New table `renewals` (one migration, RLS "own rows" like the other tables, added to realtime):

| Column | Type | Notes |
|---|---|---|
| id | uuid pk | |
| user_id | uuid, default auth.uid(), cascade | |
| vehicle_id | uuid null, cascade | null = personal (licence, breakdown cover for you rather than a car) |
| title | text not null | free text, with suggestions |
| due_date | date not null | the day it expires / must be renewed by |
| every_months | int null, > 0 | 12 for yearly; null = doesn't repeat (warranty end, one-off permit) |
| document_path | text null | `{user_id}/{renewal_id}.jpg` in a new private `documents` bucket |
| bill_id | uuid null → log_entries(id) on delete set null | the repeating bill this renewal keeps priced, if any |
| note | text null | policy number, provider, anything |

The `documents` bucket copies the `receipts` bucket: private, 5 MB, `image/jpeg`, the same four
own-folder policies. Deleting an account removes the user's documents the same way it removes receipts.

### Suggestions

The title field suggests: MOT, Insurance, Road tax, Driving licence, Breakdown cover, Warranty,
Parking permit. Choosing a suggestion pre-fills the repeat (12 months for all but Warranty, which
doesn't repeat, and Driving licence, 120 months). US users see "Registration" and "Inspection"
instead of "Road tax" and "MOT" (from the phone's region, like the Log's defaults). Any text is allowed.

### The Renewals tab

Fifth tab, after Log. Grouped like Schedule: **Overdue**, **This month**, **Later**. Each row shows
the title, the car (or "You"), the due date as "in 23 days" / "3 days overdue", and a document icon
if a photo is attached. Tap opens the form. A row's menu: **Renewed**, Edit, Delete.
Empty state invites adding the first one. A FAB "New renewal". The Home screen is unchanged.

### Renewed

A sheet asks, in this order:

1. **New expiry date**: pre-filled with due date + `every_months` (editable; for a non-repeating
   renewal it starts empty and the renewal can instead be ended).
2. **What did it cost?** (optional) and **Paid** yearly / monthly / one-off.
3. **New certificate photo?** (optional; replaces the old one).

On save:

- The renewal's `due_date` becomes the new date.
- With no price: nothing is logged.
- **Personal renewals** (no car) skip the price question and never log a cost: the Log is about what
  cars cost. "Paid by" isn't offered for them either. *(Owner's decision.)*
- **Linked to a repeating bill** (any period): the sheet doesn't ask how it's paid. That bill gets the
  new price from **the first payment on or after the old expiry date** (old rule ends the day before,
  new rule keeps the bill's own day, as the Log's price-change rule does), and `bill_id` moves to the
  new rule's row. *(Builder-check call.)*
- **Not linked, paid yearly or one-off:** add a one-off bill dated today (the day it was paid),
  category from the title where it matches a Log category (Insurance, Road tax), else Other. Each
  yearly Renewed adds one, so nothing is counted twice.
- **Not linked, paid monthly:** create a monthly repeating bill starting on the old expiry date and link it.
- Linking an existing repeating bill is offered in the renewal form ("Paid by: [repeating bill]").
- **Keeping the link:** whenever the Log splits a repeating bill for a price change, any renewal whose
  `bill_id` is the old row is moved to the new row (one extra update in the Log's save). *(Builder-check call.)*
- **Non-repeating renewals** (`every_months` null) show **Remove** instead of **Renewed**: it deletes the
  renewal and its photo after a confirmation, and leaves any linked bill alone. *(Builder-check call.)*

### Reminders: one planner for all notifications

Today `ReminderProvider` schedules job reminders and then cancels **every other pending
notification** on the phone. Renewal reminders and the odometer nudge would be wiped on every sync.
So the provider becomes the single planner of all local notifications: it watches jobs **and**
renewals, plans job reminders, renewal reminders and the monthly odometer nudge, and keeps only that
plan. Notification ids are derived from the item's id with a per-kind prefix so they never collide.

- **Renewal reminder:** the same `reminderTime` rule (lead days before, at the reminder hour, or on
  the day). Text: "Insurance · in 7 days" / "Ford Focus · 9 Jan 2027. Renew it in I Am A Mechanic."
- **Overdue:** no repeated nagging; the tab shows it as overdue.
- **Reminders off** (existing switch) turns off all three kinds.

### Odometer check-in

- Once a month, at the reminder hour, on the day of the month the user turned it on. On by default for
  users with at least one car; a switch in Settings → Reminders turns it off.
- Skipped for a month if every car had a reading in the last 14 days: a Log entry with an odometer,
  or a car-form or check-in save, which the phone records locally (SharedPreferences). No database
  change; the nudge is per phone anyway. *(Builder-check call.)*
- Tapping the notification opens the app on a small sheet: one odometer field per car (prefilled with
  the current reading), Save. A lower reading than the car's current one is refused with a message
  ("That's lower than the 84,300 mi already recorded").
- This needs notification tap handling, which the app doesn't have yet. Each notification gets a
  payload (`job:<id>`, `renewal:<id>`, `odometer`). Tapping a job reminder opens Schedule, a renewal
  reminder opens that renewal, the odometer nudge opens the sheet.

## Error handling

- Saving a renewal or Renewed fails (no signal): the form keeps what was typed; toast "Couldn't save,
  try again" (as in the Log).
- Renewed is several writes (renewal, then bill). The renewal date moves first; if the bill write
  fails, the toast says the renewal saved but the cost didn't, with a way to log it from the Log.
- A photo upload failure keeps the renewal and says so, like receipts.

## Testing

- Unit: next due date from `every_months` (month-end days clamp like the Log), notification planning
  across jobs + renewals + odometer (no kind cancels another), notification ids don't collide,
  odometer nudge skipped after a recent mileage change.
- Widget/screenshot: Renewals tab (grouped, empty, dark), renewal form, Renewed sheet (one-off,
  monthly with a linked bill), odometer sheet including the lower-reading refusal.
- Emulator: a renewal reminder fires at the expected time alongside a job reminder; tapping it opens
  the renewal; account deletion removes document photos.

## Left to the builder

Exact copy, icons, layout spacing, the shape of the providers, and whether the Renewed sheet is a
bottom sheet or a page, following the existing Windscreen Sticker style (DESIGN.md).
