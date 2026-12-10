---
version: 1
slug: "lib-main-dart"
primary_target: "lib/main.dart"
related_targets: []
---

# Surface brief: app (all screens)

Scope: the whole I Am A Mechanic app, Android + iOS, one shared design: Apple HIG principles (clarity, deference, depth, grouped lists, large titles) with Android's native Material controls (switches, NavigationBar, back gesture, dialogs, snackbars). Mode: Operate.
Job: see what's due next at a glance; log jobs, costs, renewals and cars in few taps; read each car's history.
Constraints: calm and premium (user answer); light and dark both finished; Home keeps one lead card for the next job, redrawn (user answer); no racing clichés, template look, density or playfulness.

## Direction contract

THESIS: Each car is presented like its own page in a premium car brochure: quiet space, its paint colour as its one ink, the next job set as the headline spec. Refuses the category dashboard of a car-photo hero, stat tiles and a blue accent.

OWN-WORLD: Neutral showroom ground (#F2F3F5; night #0E0F11), white inset-grouped sections with no borders, near-black ink (#15171A) for actions. Named paints (Abyss Blue, Moss, Graphite, Glacier, Aubergine, Bronze), one per car, reserved for that car's lead card, its swatch and its selected state. Archivo Expanded light (wdth 125, wght 300) for numerals and large titles, Archivo regular for reading, tabular figures for every number. Red only for overdue, amber only for due within 7 days. Raises: one reserved ink (orienteering); hierarchy by type scale, no boxes (metro); numerals as heroes (specimen); nothing labelled twice, no caps eyebrows (catalogue); every history row at one scale and baseline (botanical).

STORY: The owner opens the app, reads the painted lead card (how many days, which job, which car), marks it done or snoozes it, and sees what comes after in one grouped list. Cars, Schedule, Log and Renewals are a tab away; each reads like a spec page.

FIRST VIEWPORT: Large title "Up next" with settings at right. A full-width card painted in that car's colour, radius 20: job and car on one line, the day count at 64sp Expanded light with "days" beside it, the due date, then Mark done (white filled) and Snooze (white text). Below: "Coming up" grouped list of jobs and renewals by date. Material NavigationBar, five tabs. FAB "New job".

FORM: The Owner's Brochure, position 4 on the ordered list; seed key ab56df9a. Signature interaction: the paint card settles in (fade and 12dp rise, 360ms ease-out); marking done slides it away and the next car's paint crossfades in. Reduce motion makes it a crossfade.

FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
