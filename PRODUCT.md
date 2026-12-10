# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

One shared Material 3 design ships on both Android and iOS (confirmed); iOS is not adapted to Cupertino.

## Users
Everyday car owners tracking one or a few personal vehicles. They open the app briefly: to log a service they just had, check what is due next, or react to a reminder notification.

## Product Purpose
Keep a car's upkeep on schedule without remembering it. The owner records their vehicles, schedules maintenance tasks with due dates, gets a notification a week before each is due, and marks tasks done, which moves them into a service history. Success: nothing overdue slips by, and the history is there when selling the car or visiting a garage.

## Positioning
Undecided. No claim beyond "simple personal car maintenance tracker" has been confirmed.

## Operating Context
- Phone, one-handed, often in or near the car or at a garage counter.
- Entry points: app launch, or a local reminder notification for a task due in 7 days.
- Data syncs live through Supabase (realtime), per signed-in user, isolated by row-level security.

## Capabilities and Constraints
- Email/password accounts (Supabase Auth); sign up, sign in, password reset email, change password, sign out. Email confirmation is off.
- Vehicles: make, model, year, mileage; add, edit, delete.
- Maintenance tasks: name, vehicle, due date; add, edit, snooze, complete. Completing a task moves it into the service log.
- Service log: completed services per vehicle, newest first.
- Reminders: local notifications 7 days before due (or within a minute if already closer).
- Profile and settings: profile details, light/dark theme toggle.
- Flutter + Provider; feature-first folders (model, repository, provider, screens).
- Product name: "I Am A Mechanic" (confirmed), replacing "Flutter Car App".

## Brand Commitments
- Name: I Am A Mechanic. The voice is the owner's own capable, hands-on mechanic: plain-spoken, practical, reassuring.
- Light and dark mode must both ship finished.
- Nothing else in the current look is binding: the red-orange seed colour, Lato and current layouts may all be replaced.

## Evidence on Hand
No real users, testimonials, screenshots, logos or store assets exist. Do not fabricate any.

## Product Principles
1. What is due next is the first thing the owner sees.
2. Logging something takes seconds and few taps.
3. Every vehicle's history is trustworthy and easy to read back later.
4. Calm, not nagging: reminders inform without alarm.
5. Premium and quiet: no racing or sporty clichés, no template look, not dense or techy, not playful (confirmed avoids).
