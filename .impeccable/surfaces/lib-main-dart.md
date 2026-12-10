---
version: 1
slug: "lib-main-dart"
primary_target: "lib/main.dart"
related_targets: []
---

# Surface brief: app (all screens)

Scope: the whole I Am A Mechanic app, Android + iOS, one shared Material 3 design. Mode: Operate.
Job: see what's due next at a glance; log tasks, cars and completed services in few taps; read each car's history.
Constraints: light and dark both finished; avoid racing clichés, template look, density, playfulness.

## Direction contract

THESIS: The app is the "next service due" sticker your mechanic leaves on the windscreen. It refuses the category default of a greeting, a stat row and same-size cards: Home leads with one physical-feeling sticker holding the single next job.

OWN-WORLD: Cool glass-white ground (#F4F6F8) and navy ink (#0F1B2D), print blue (#1E5BD8) as the only brand colour, red (#E5483B) for overdue, amber for due within 7 days. Dark: night windscreen navy (#0B1220) with lifted blue (#7AA2FF). Archivo for UI, Archivo Narrow semibold caps for printed field labels. Sticker = white card, blue reversed header band, thin inset print rule, ruled fill-in fields.

STORY: The owner opens the app, reads the sticker (which car, which job, when, how many days), marks it done or snoozes it, and sees what comes after it below. Cars, Schedule and History are a tab away.

FIRST VIEWPORT: Large top app bar "I Am A Mechanic" with settings. The sticker fills the width under it, tilted -1 degree: band "NEXT SERVICE DUE" (red "SERVICE OVERDUE" when late), due date in large type with "in 12 days", ruled VEHICLE / JOB / AT rows, Mark done and Snooze buttons. Below: "Coming up" list. Bottom NavigationBar: Home, Cars, Schedule, History. FAB "New job".

FORM: Windscreen service sticker, position 1 on the ordered list; seed key d0a328c0. Signature interaction: the sticker is applied once on first paint (settles from scale 1.03 and a lifted shadow); marking it done peels it away and the next job's sticker lands. Reduce motion makes both a crossfade.

FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance

Also in scope: app icon (adaptive Android + iOS), native splash (light/dark), device app name "I Am A Mechanic".

ADAPTATIONS (cited after finish review):
- Overdue band ink is #C8372A, not #E5483B: white 12sp caps on #E5483B is ~3.9:1; #C8372A is ~5.2:1.
- Dark mode sticker face is navy #16213A, not white: a white card on #0B1220 glares at night and breaks dark mode for drivers checking the app in a car. The printed band inks stay constant because they are the sticker's physical print.
- Tilt is -0.75° (contract -1°): keeps the ruled rows legible at 1.3x text.
