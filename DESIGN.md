---
name: I Am A Mechanic
description: The "next service due" sticker your mechanic leaves on the windscreen, as a personal car-upkeep app.
colors:
  primary: "#1E5BD8"
  on-primary: "#FFFFFF"
  primary-container: "#DCE6FB"
  secondary: "#0F1B2D"
  secondary-container: "#DDE4EE"
  tertiary: "#8A5A00"
  tertiary-container: "#FCEBC7"
  on-tertiary-container: "#3D2700"
  error: "#C8372A"
  error-container: "#FBE1DD"
  on-error-container: "#5C120A"
  band-blue: "#1E5BD8"
  band-red: "#C8372A"
  surface: "#F4F6F8"
  on-surface: "#0F1B2D"
  on-surface-variant: "#4B5A70"
  surface-container-lowest: "#FFFFFF"
  surface-container-low: "#EEF1F5"
  surface-container-high: "#E1E6ED"
  outline: "#8592A6"
  outline-variant: "#D3DAE4"
  sticker-face: "#FFFFFF"
  sticker-rule: "#C7D3EA"
  primary-dark: "#7AA2FF"
  on-primary-dark: "#08245F"
  secondary-container-dark: "#26334D"
  tertiary-dark: "#F2B544"
  tertiary-container-dark: "#4A3300"
  error-dark: "#FF8A7E"
  error-container-dark: "#6B1A12"
  surface-dark: "#0B1220"
  on-surface-dark: "#E8EDF5"
  on-surface-variant-dark: "#A7B3C6"
  surface-container-lowest-dark: "#070C17"
  surface-container-low-dark: "#101828"
  surface-container-high-dark: "#1B2740"
  outline-variant-dark: "#2A3650"
  sticker-face-dark: "#16213A"
  sticker-rule-dark: "#2E3D5E"
typography:
  display:
    fontFamily: "Archivo"
    fontSize: "40px"
    fontWeight: 800
    lineHeight: 1.05
    letterSpacing: "-0.8px"
    fontVariation: "'wght' 800, 'wdth' 88"
  headline-large:
    fontFamily: "Archivo"
    fontSize: "32px"
    fontWeight: 750
    lineHeight: 1.1
    letterSpacing: "-0.5px"
    fontVariation: "'wght' 750, 'wdth' 90"
  headline-medium:
    fontFamily: "Archivo"
    fontSize: "28px"
    fontWeight: 700
    lineHeight: 1.15
    letterSpacing: "-0.3px"
    fontVariation: "'wght' 700, 'wdth' 92"
  headline-small:
    fontFamily: "Archivo"
    fontSize: "24px"
    fontWeight: 700
    lineHeight: 1.2
    letterSpacing: "-0.2px"
    fontVariation: "'wght' 700, 'wdth' 100"
  title-large:
    fontFamily: "Archivo"
    fontSize: "20px"
    fontWeight: 650
    lineHeight: 1.25
    fontVariation: "'wght' 650, 'wdth' 100"
  title-medium:
    fontFamily: "Archivo"
    fontSize: "16px"
    fontWeight: 600
    lineHeight: 1.3
    letterSpacing: "0.1px"
    fontVariation: "'wght' 600, 'wdth' 100"
  body-large:
    fontFamily: "Archivo"
    fontSize: "16px"
    fontWeight: 400
    lineHeight: 1.45
    fontVariation: "'wght' 400, 'wdth' 100"
  body-medium:
    fontFamily: "Archivo"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.45
    fontVariation: "'wght' 400, 'wdth' 100"
  label-large:
    fontFamily: "Archivo"
    fontSize: "14px"
    fontWeight: 600
    letterSpacing: "0.2px"
    fontVariation: "'wght' 600, 'wdth' 100"
  label-medium:
    fontFamily: "Archivo"
    fontSize: "12px"
    fontWeight: 600
    letterSpacing: "0.3px"
    fontVariation: "'wght' 600, 'wdth' 100"
  print-label:
    fontFamily: "Archivo"
    fontSize: "11px"
    fontWeight: 650
    letterSpacing: "1.4px"
    fontVariation: "'wght' 650, 'wdth' 78"
rounded:
  badge: "8px"
  sticker: "10px"
  chip: "10px"
  date-block: "10px"
  field: "12px"
  card: "16px"
  sheet: "24px"
  full: "9999px"
spacing:
  ruled-row: "9px"
  xs: "8px"
  sm: "12px"
  md: "16px"
  sticker-inset: "18px"
  gutter: "20px"
  lg: "24px"
  section: "28px"
  xl: "32px"
components:
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    typography: "{typography.label-large}"
    rounded: "{rounded.full}"
    padding: "0 24px"
    height: "52px"
  button-outlined:
    backgroundColor: "transparent"
    textColor: "{colors.primary}"
    typography: "{typography.label-large}"
    rounded: "{rounded.full}"
    padding: "0 24px"
    height: "52px"
  button-text:
    textColor: "{colors.primary}"
    typography: "{typography.label-large}"
    height: "48px"
  fab-extended:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    typography: "{typography.label-large}"
  service-sticker:
    backgroundColor: "{colors.sticker-face}"
    textColor: "{colors.on-surface}"
    rounded: "{rounded.sticker}"
    padding: "18px"
  sticker-band:
    backgroundColor: "{colors.band-blue}"
    textColor: "#FFFFFF"
    typography: "{typography.print-label}"
    padding: "11px 18px 10px"
  sticker-band-overdue:
    backgroundColor: "{colors.band-red}"
    textColor: "#FFFFFF"
    typography: "{typography.print-label}"
    padding: "11px 18px 10px"
  ruled-field:
    textColor: "{colors.on-surface}"
    typography: "{typography.title-medium}"
    padding: "9px 0"
  due-badge-overdue:
    backgroundColor: "{colors.error-container}"
    textColor: "{colors.on-error-container}"
    typography: "{typography.label-medium}"
    rounded: "{rounded.badge}"
    padding: "5px 10px"
  due-badge-soon:
    backgroundColor: "{colors.tertiary-container}"
    textColor: "{colors.on-tertiary-container}"
    typography: "{typography.label-medium}"
    rounded: "{rounded.badge}"
    padding: "5px 10px"
  due-badge-later:
    backgroundColor: "{colors.surface-container-high}"
    textColor: "{colors.on-surface-variant}"
    typography: "{typography.label-medium}"
    rounded: "{rounded.badge}"
    padding: "5px 10px"
  date-block:
    backgroundColor: "{colors.surface-container-lowest}"
    textColor: "{colors.on-surface}"
    rounded: "{rounded.date-block}"
    padding: "6px 0"
    width: "52px"
  card:
    backgroundColor: "{colors.surface-container-lowest}"
    rounded: "{rounded.card}"
    padding: "16px 8px 18px 20px"
  input:
    backgroundColor: "{colors.surface-container-lowest}"
    textColor: "{colors.on-surface}"
    typography: "{typography.body-large}"
    rounded: "{rounded.field}"
  chip:
    textColor: "{colors.on-surface}"
    typography: "{typography.label-large}"
    rounded: "{rounded.chip}"
  navigation-bar:
    backgroundColor: "{colors.surface-container-low}"
    textColor: "{colors.on-surface-variant}"
    typography: "{typography.label-medium}"
    height: "72px"
  navigation-indicator:
    backgroundColor: "{colors.secondary-container}"
    textColor: "{colors.on-surface}"
  bottom-sheet:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.sheet}"
---

# Design System: I Am A Mechanic

## Overview

**Creative North Star: "The Windscreen Sticker"**

The app is the "next service due" sticker a mechanic leaves on the windscreen. Home leads with one physical-feeling sticker that holds the single next job; everything else (Cars, Schedule, History) is plain, quiet Material 3 on a cool glass-white ground, so the one printed object carries all the character. The voice of the surface is a capable garage's job card: printed caps field labels, ruled fill-in lines, a reversed ink band, a tear-off date.

Density is calm and one-handed: 20dp gutters, generous 52dp buttons, list rows with a date block on the left and one urgency badge. Colour is almost entirely navy ink on glass-white with print blue as the only brand colour; red and amber appear only to say something is late or close. Dark mode is a night windscreen: deep navy ground, lifted blue, and a navy sticker face so nothing glares in a car at night, while the sticker's printed band inks stay physically the same.

The one shared design ships unchanged on Android and iOS (Material 3, no Cupertino adaptation). This system was recorded from the shipped build after the finish-review fixes (commit a9c91e9); the descriptive language comes from the direction contract, not from a separate user confirmation round.

**Key Characteristics:**
- One signature object: the tilted, die-cut service sticker on Home, applied once and peeled away when done.
- Archivo variable everywhere; width axis does the work of a second family (wdth 78 for printed labels, 88-92 for display and headlines).
- Flat outlined surfaces; the sticker is the only content surface that casts a shadow.
- Print blue is the only brand colour; red means overdue, amber means due within 7 days, nothing else.
- Light and dark both finished; printed band inks are constant across modes.

## Colors

Navy ink on cool glass-white, one print blue, and two urgency inks that only ever mean "late" and "soon".

### Primary
- **Print Blue** (`primary`; night: `primary-dark`): the only brand colour. Filled buttons, the extended FAB, focused field borders, floating labels, text buttons, the month on an on-time date block. In dark mode it lifts to a pale blue with navy text on it.
- **Band Blue** (`band-blue`): the reversed header band of the sticker ("NEXT SERVICE DUE"). Same physical ink in light and dark; never themed.

### Secondary
- **Windscreen Navy** (`secondary`): the ink colour of the whole app (it is also `on-surface`) and the launcher icon background. `secondary-container` is the NavigationBar selection pill.

### Tertiary
- **Workshop Amber** (`tertiary`, `tertiary-container`; night: `tertiary-dark`): due within 7 days, only, via the `soon` status role and the soon badge. Never decorative.

### Error
- **Overdue Red** (`error`; night: `error-dark`): overdue date text on the sticker, the date-block month for an overdue job, "n days late" in History, destructive actions (Delete, Sign out). `error-container` backs the overdue badge.
- **Band Red** (`band-red`): the "SERVICE OVERDUE" band. Constant across modes. Deliberately darker than the contract's #E5483B so 12sp white caps hold about 5.2:1.

### Neutral
- **Glass White** (`surface`; night: `surface-dark`): scaffold, app bars, bottom sheets.
- **Card White** (`surface-container-lowest`): cards, inputs, date blocks, dialogs.
- **Steel Grey Text** (`on-surface-variant`): secondary text, print labels, list icons, hints.
- **Hairline** (`outline-variant`): card and field borders, dividers, chip outlines. `outline` is reserved for outlined-button strokes.
- **Sticker Face / Sticker Rule** (`sticker-face`, `sticker-rule`; night: navy face `sticker-face-dark`): the sticker's paper and its ruled lines and edge.

### Named Rules
**The One Ink Rule.** Print blue is the only brand colour. Red and amber are status inks, not accents: if it is not overdue or due within 7 days, it is not red or amber.

**The Constant Print Rule.** Band inks (`band-blue`, `band-red`) with white caps are the sticker's physical print and do not change with the theme; only the sticker face and rule colours switch for night.

## Typography

**Display Font:** Archivo (variable, wght + wdth axes; bundled `assets/fonts/Archivo.ttf`)
**Body Font:** Archivo
**Label/Mono Font:** Archivo at wdth 78 for printed caps labels (the contract's "Archivo Narrow" is realised as the width axis of the same file)

**Character:** One grotesque doing two jobs: condensed and heavy for dates and headlines like a printed sticker, normal width and regular for reading.

### Hierarchy
- **Display** (800, 40px, 1.05, wdth 88): the due date on the sticker only.
- **Headline** (750/700, 32/28/24px, 1.1-1.2, wdth 90-100): large app bar titles, brand header on sign-in, the blank sticker's title, car names on Cars cards, dialog titles.
- **Title** (650/600, 20/16/14px, 1.25-1.3): section headers ("Coming up", year groups), list-tile titles, ruled-field values.
- **Body** (400, 16/14/12px, 1.45/1.4): supporting copy, list subtitles ("Toyota Corolla · 85,000 km"), hints, the reminder note.
- **Label** (600, 14/12/11px, +0.2-0.4px): button text (15px on filled, outlined and FAB), badges, NavigationBar labels.
- **Print Label** (650, 11px, +1.4px, wdth 78, uppercase text): field and group names; 12px inside the sticker band.

### Named Rules
**The Explicit Axes Rule.** Archivo's default instance is SemiBold, so every style sets `wght` and `wdth` explicitly through the `archivo()` helper. Never set a FontWeight alone.

**The Printed Label Rule.** Caps print labels only name a value or a group of fields (VEHICLE, JOB, DUE AT, ODOMETER, CAR, ACCOUNT, the month on a date block). Never as a standalone line above a headline or as decoration.

## Layout

Single column, phone first. Horizontal gutter is 20dp on every scrolling screen (24dp on sign-in and sign-up). Top-level tabs (Home, Cars, Schedule, History) use a Large collapsing app bar; pushed screens (Settings, New job, Profile) use a standard app bar. Section headers sit 28dp below the previous block with 8dp under them. List rows are 10dp vertical padding, a 52dp date block, 16dp gap, and dividers inset 88dp so they start at the text column. Lists end with 96dp bottom space where a FAB floats. Bottom NavigationBar is 72dp with four destinations.

Large text: above 1.125x (16sp scales past 18) or on widths under 320dp, sticker actions stack full-width with 8dp between instead of sitting in a row.

## Elevation & Depth

Flat by default and tonal: cards and inputs sit at elevation 0 with a 1dp `outline-variant` hairline, `surfaceTint` is transparent and app bars do not darken on scroll. Depth comes from the step between `surface` and `surface-container-lowest`. The sticker is the one content surface that casts a shadow, a soft navy shadow that reads as paper on glass. Transient Material overlays (FAB, menus, dialogs, snackbars) keep their default M3 elevation.

### Shadow Vocabulary
- **Sticker at rest** (navy `shadow` at 10%, offset 0 4, blur 14): the applied sticker.
- **Sticker lifted** (navy at 18%, offset 0 14, blur 32): the first frame of the apply motion, easing to rest.

### Named Rules
**The Paper On Glass Rule.** Only the sticker lifts off the windscreen. Cards, tiles and fields stay flat with a hairline.

## Shapes

Small, practical radii that read as die-cut card stock rather than soft app chrome: 8dp badges, 10dp sticker, chips and date blocks, 12dp fields, 16dp cards and the brand mark, 24dp top corners on bottom sheets. Buttons and the FAB keep the M3 stadium shape. The sticker has a 1dp rule edge, a second thin print rule inset 5dp from the die-cut edge with a 6dp radius at 70% opacity, and is rotated -0.75 degrees. It is the only tilted element in the app.

## Components

### Buttons
- **Shape:** stadium pill (full radius), 52dp minimum height, 24dp side padding, label 15px 600.
- **Primary:** filled print blue with white label ("Mark done", "Book job", "Add a car"); icon leads when it names the action (check, add).
- **Outlined:** 1dp `outline` stroke, print-blue label ("Snooze a week", secondary Mark done in the editor).
- **Text:** 48dp minimum; used for row-level links ("See schedule") and dialog actions. Destructive dialog action takes `error`.
- **FAB:** extended "New job" in print blue on Home when there is a car and a booked job.

### Chips
- **Style:** 10dp radius, `outline-variant` stroke, label-large text.
- **State:** action chips fill the job field in New job with common jobs; filter chips select a car in History with no checkmark, selection shown by fill.

### Cards / Containers
- **Corner Style:** 16dp.
- **Background:** `surface-container-lowest`.
- **Shadow Strategy:** none (see Elevation & Depth).
- **Border:** 1dp `outline-variant`.
- **Internal Padding:** 20 left, 16 top, 18 bottom, 8 right to leave room for the overflow menu. Car cards show the name, a row of print-labelled stats (YEAR, ODOMETER, BOOKED JOBS) and the next job with its badge.

### Inputs / Fields
- **Style:** filled `surface-container-lowest`, 12dp radius, 1dp `outline-variant` border.
- **Focus:** 2dp print-blue border, floating label turns print blue.
- **Error / Disabled:** 1dp error border, 2dp when focused; messages say what to do ("Choose which car this job is for").
- **Labelling:** one labelling system per form. New job uses print labels above each group (CAR, JOB, WHEN) with hint text inside the fields; the other forms use M3 floating labels.

### Navigation
- **Style:** M3 NavigationBar, 72dp, `surface-container-low`, selection pill `secondary-container`, labels label-medium in `on-surface` when selected and `on-surface-variant` otherwise. Destinations: Home, Cars, Schedule, History. Settings is a gear in Home's Large app bar.

### Feedback
- **Snackbar:** floating, inverse surface. Mark done and Snooze always offer Undo instead of a confirmation dialog; irreversible deletes ask first with a dialog that names exactly what is lost.

### Service Sticker (signature)
The next job, on a white (night: navy) die-cut face. Top: a full-width band in band blue reading "NEXT SERVICE DUE", or band red "SERVICE OVERDUE" when late, white 12px print label. Body (18dp inset): the due date in Display (red when overdue), a due badge, then three ruled fields VEHICLE / JOB / DUE AT (76dp label column, title-medium value, 1dp `sticker-rule` underline, 9dp vertical padding). Footer: Mark done (filled, expands) and Snooze a week (outlined). Tapping the face opens the job.
- **Blank sticker:** the same band and ruled fields left empty, with a headline ("Nothing booked" / "Add your first car"), one line of body and a single filled action. This is the first-run and empty state on Home.
- **Apply motion:** on first paint the sticker settles from scale 1.03 with the lifted shadow to rest, 420ms ease-out-cubic.
- **Peel motion:** when marked done the old sticker lifts away pivoting at its top-right corner (rises 90dp, rotates about 0.22 rad in plane and tips back about 0.5 rad, fading out) over 320ms ease-in-cubic, while the next sticker fades in.
- **Reduce motion:** both become a 150ms crossfade and the sticker appears at rest.

### Due Badge and Date Block
- **Due badge:** 8dp-radius pill, label-medium, plain-language text ("In 12 days", "Tomorrow", "3 days overdue", "In 3 months"). Red container if overdue, amber if due within 7 days, neutral grey otherwise.
- **Date block:** 52dp-wide tear-off date with a 10dp radius and hairline border: print-label month over a 22px 750 wdth-90 day number. The month is print blue for upcoming, red for overdue, steel grey in History.

### Brand Mark
The launcher icon is the sticker itself: a rotated white service sticker with a print-blue band, three ruled fields with label stubs and a folded bottom-right corner, on Windscreen Navy (#0F1B2D, the adaptive-icon background). The same mark appears at 64dp with a 16dp radius on the sign-in and sign-up headers, as the native splash logo on #F4F6F8 (light) and #0B1220 (dark), as an adaptive monochrome layer, and as the notification icon `ic_stat_mark`. Device name: "I Am A Mechanic".
- **Provenance:** every shipping raster under `android/app/src/main/res`, `ios/Runner/Assets.xcassets` and `assets/brand` (42 PNGs) is authored in code by the PIL script `brand.py` and carries a `provenance` tEXt chunk saying so. Regenerate from the script; never hand-edit or replace with a traced or stock image.

## Do's and Don'ts

### Do:
- **Do** lead Home with one sticker holding the single next job; everything else goes below it or a tab away.
- **Do** set both `wght` and `wdth` on every Archivo style through `archivo()`.
- **Do** keep the 20dp gutter, 52dp buttons and a 76dp print-label column on ruled fields.
- **Do** use red only for overdue and amber only for due within 7 days, in both modes.
- **Do** keep band inks and white band text identical in light and dark; switch only the sticker face and rule.
- **Do** offer Undo on Mark done and Snooze; confirm only irreversible deletes.
- **Do** stack sticker actions above 1.125x text or below 320dp width rather than truncating labels.
- **Do** give every motion a reduce-motion crossfade.

### Don't:
- **Don't** add a second brand colour or use red and amber decoratively.
- **Don't** tilt, shadow or band anything other than the service sticker; cards stay flat with a hairline.
- **Don't** use a print label as an eyebrow above a headline or as decoration; it names a field or group.
- **Don't** put a white sticker face on the dark ground.
- **Don't** mix floating labels and print labels inside one form.
- **Don't** use racing or sporty cues, greeting headers, stat rows or same-size card grids on Home.
