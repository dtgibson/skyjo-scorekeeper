# Design Refinement — Apple Compliance and Upkeep

**Status: approved by the user on 2026-12-24, with the recommended answer to all four open
choices** (dark tint `#9A94FF` / `#C4C0FF`, system card fill, main buttons stay solid,
selected chip names in normal text color for every player). Mockup:
`pipeline/apple-compliance-and-upkeep/design.html` (today beside proposed for the four
screens in dark mode, with an Increase Contrast switch; solid beside glass; a live chip
panel; a tab for each layout). This document is the build spec. Where the mockup and this
text disagree, this text wins.

**A polish round followed.** The last section of this document, "Polish round", specifies
seven follow-up fixes. The user accepted all seven on 2026-12-24, and they are built on top
of everything above it. The mockup opens on the polish round; the approved round-one content
is in its own tab.

Extends `pipeline/ios-27-platform-readiness/design-refinement.md` and
`pipeline/iphone-duo-optimization/design-refinement.md`. No layout in either is changed.
The design system is still `brand.md` plus `Theme.swift`; this adds to it.

**How it was checked.** Every "proposed" picture in the mockup is a simulator capture of a
scratch copy of the app (outside the repo) with these values applied: iPhone 17 Pro Max and
iPad Pro 13-inch (M5) on iOS 27.2, and iPhone Duo in a 951×669pt resized window with the
stand-in fold from the store tooling. Surface colors below were sampled from those
captures; ratios are WCAG 2.1 relative-luminance contrast.

## Visual Direction

Same app, readable in the dark. The brand indigo keeps its job as the fill behind white
words. Wherever indigo is itself the words, a tint or an outline, it gets a lighter value in
dark mode, and a paler one again with Increase Contrast. Cards move to the system's own
grouped card color so lists stand off the background the way they do in Settings. Light
mode keeps every color it has today. The main buttons stay solid.

## Open choices (recommendation first)

| # | Choice | Recommended | Alternative |
|---|---|---|---|
| 1 | Dark brand color for words, tints, outlines | `#9A94FF`, and `#C4C0FF` with Increase Contrast | Any value that keeps 4.5:1 on `#2C2C2E` |
| 2 | Card fill | `secondarySystemGroupedBackground` | none offered |
| 3 | Pinned main buttons | **Stay solid**, today's layout, no scroll edge effect | Apple's prominent glass style on iOS 26+ (needs a follow-up spec) |
| 4 | Selected chip name | **Normal text color for every player** (the one light-mode change) | Indigo player only; light mode untouched |

Choices 3 and 4 are the user's to make. The rest of this spec is written for the
recommended answers; the alternative for 4 is spelled out where it differs.

---

## Screens / Views

### Theme.swift — two roles for the brand

Names are suggestions; the values and behavior are the spec.

| Token | Role | Light | Dark | Light + IC | Dark + IC |
|---|---|---|---|---|---|
| `Theme.brand` / `Theme.brandHighContrast` | Fill behind white words | `#3730A3` | `#3730A3` | `#2A2475` | **`#3730A3`** (was `#2A2475`) |
| `Theme.brandTint` / `Theme.brandTintHighContrast` (new) | Words, tints, outlines, washes | `#3730A3` | **`#9A94FF`** | `#2A2475` | **`#C4C0FF`** |
| `Theme.card` (new) | Card fill | white | `#1C1C1E`, `#2C2C2E` in a sheet | white | `#242426`, `#363638` in a sheet |
| `Theme.playerTint(at:highContrast:)` (new) | A player's color as an outline or wash | as `playerColor` | standard palette; indigo → `brandTint` | as `playerColor` (HC) | standard palette; indigo → `brandTintHighContrast` |

- sRGB components: `#9A94FF` = (0.604, 0.580, 1.000); `#C4C0FF` = (0.769, 0.753, 1.000).
- `Theme.card` is `Color(.secondarySystemGroupedBackground)`. iOS supplies all four values;
  nothing is hardcoded. It replaces `Color(.systemBackground)` as the card fill, which in
  dark mode is the same color as `systemGroupedBackground` at both levels.
- Each brand token carries its own light and dark value (the scratch copy used
  `Color(UIColor { $0.userInterfaceStyle == .dark ? … : … })`). Views keep choosing the
  Increase Contrast variant from `@Environment(\.colorSchemeContrast)`, as `CLAUDE.md`
  requires.
- Rule of thumb for the two brand roles: **white sits on it → `brand`; it sits on the
  background → `brandTint`.**
- On dark, Increase Contrast never darkens: the fill stays `#3730A3` (the old `#2A2475` is
  1.6:1 against black) and gains an outline instead; player outlines keep the standard
  palette. `playerPaletteHighContrast[0]` follows `brandHighContrast` so the indigo avatar
  does not darken on dark either.

### GameSetupView and PlayerRowView

- Title "Skyjo Scorekeeper": `brandTint` (IC: `brandTintHighContrast`).
- Player list card and the Add Player row: `Theme.card`.
- Empty avatar for the indigo player (the "1" before a name is typed): digit and its 15%
  wash use `Theme.playerTint`. Filled avatars are unchanged.
- Start Game: see *PrimaryButtonStyle*.

### ScoringView

- `activeBrand` (toolbar tint and the two-page "Round N" heading): `brandTint` /
  `brandTintHighContrast`. This keeps the 2026-09-26 system toolbar decision; only the tint
  changes.
- Standings card: `Theme.card`. The leader's green wash (7%) and crown are unchanged.

### ScoreEntrySheet

- Score rows card and chips card: `Theme.card` (a step lighter than the sheet).
- Focus outline (`ScoreInputRow`): `brandTint` / `brandTintHighContrast`, still 2pt.
- Selected chip (`SkyjoChip`), recommended:
  - name: `Color(.label)` for every player, in every appearance (today: the player's color);
  - outline (1.5pt) and wash (10%): `Theme.playerTint`;
  - dot: unchanged (`playerColor` fill, `playerTextColor` letter).
- Selected chip, alternative (if the user declines the light-mode change): name stays
  `Theme.playerTint`, so only the indigo player's chip changes, and only in dark mode.
- Keys, divider, Confirm position: unchanged. No glass on keys or rows (out of scope).

### WinView

- `activeBrand` (headline, hero gradient at 7%, Start Fresh text): `brandTint` /
  `brandTintHighContrast`.
- Winner's row wash: `brandTint` at 18% (today `brand` at 18%, which is invisible on dark).
- Start Fresh as a pill (compact layout): wash 10% in light (unchanged), **20% in dark** so
  the pill's shape still shows.
- Final standings card: `Theme.card`.

### EasterEggOverlay

- Card: `Theme.card`. Close: fill as `PrimaryButtonStyle`, including the dark Increase
  Contrast outline (13pt radius). The material behind it is unchanged.

### PrimaryButtonStyle (all four pinned buttons)

Shape (16pt), height, label and press behavior are unchanged. Stay solid: no
`glassProminent`, no `safeAreaBar`, no scroll edge effect.

| State | Light | Dark | Dark + Increase Contrast |
|---|---|---|---|
| Enabled | fill `brand`, white label (unchanged) | same | same fill, plus a 1.5pt inner outline in `brandTintHighContrast` |
| Switched off | fill at 28%, white label (unchanged) | **fill at 50%, label white at 50%** | as dark, outline at 50% |

Light + Increase Contrast is unchanged (`#2A2475`, no outline). The style needs
`@Environment(\.colorScheme)` for the two dark rules.

---

## Contrast, measured

Targets: 4.5:1 for words, 3:1 for large words and outlines; 7:1 aimed for with Increase
Contrast.

| Where | Today | Proposed | Today, IC | Proposed, IC |
|---|---|---|---|---|
| Title, win headline, Start Fresh, Round N heading (on black) | 2.11 | **8.05** | 1.61 | **12.33** |
| End Game, Undo (toolbar glass, measured `#1F1F1F`; IC `#1B1B1B`) | 1.66 | **6.32** | 1.32 | **10.11** |
| Focus outline (on the card it sits on) | 1.71 | **5.35** | 1.19 | **7.08** |
| Indigo chip outline (on the sheet card) | 1.40 | **5.35** | 1.08 | **7.08** |
| Indigo chip name (on its wash) | 1.38 | **11.9** as label | 1.06 | label |
| Start Fresh pill text on its 20% wash | — | 6.23 | — | 8.74 |
| Empty avatar digit on its wash | about 2.0 | 5.08 | — | — |
| Card against background | 1.00 | 1.23 | 1.00 | 1.36 |
| Card against sheet | 1.00 | 1.22 | 1.00 | 1.28 |
| Winner's row against card | 1.07 | 1.37 | 1.05 | 1.52 |
| Switched-off button label on its fill (dark) | white on `#0F0D2E` | 4.98 (`#8E8CA8` on `#1C1851`) | — | — |
| Main button label (white on `#3730A3`) | 9.93 | 9.93 | 13.06 | 9.93, outline 12.33 on black |

Light mode: `#3730A3` is 8.90 on the grouped background, 8.98 on the toolbar glass, 9.93 on
white; `#2A2475` is 11.71 / 11.80 / 13.06. Unchanged.

Selected chip name written in the player's color today (on its own 10% wash):

| Player color | Light | Dark | Light + IC | Dark + IC |
|---|---|---|---|---|
| Indigo | 8.34 | 1.38 | 10.84 | 1.06 |
| Orange | 2.07 | 5.15 | 4.78 | 2.06 |
| Teal | 3.05 | 3.64 | 4.66 | 2.11 |
| Vermillion | 3.42 | 3.25 | 4.73 | 2.09 |
| Blue | 4.52 | 2.49 | 6.27 | 1.57 |
| Pink-purple | 2.78 | 3.93 | 4.57 | 2.14 |
| Sky blue | 2.14 | 5.04 | 5.05 | 1.95 |
| Yellow | 1.28 | 8.15 | 4.46 | 2.19 |

With the name in `Color(.label)` every cell is above 9:1. That table is the reason for the
one light-mode change.

## Solid or glass: what the real renders showed

Both were built in the scratch copy with the system defaults, no tuning.

- **Glass (`.glassProminent`, tinted `Theme.brand`)** keeps the same indigo and white label.
  It changes the shape to a capsule with a faint rim and is a few points taller. In the
  score sheet the capsule sits under square keys and pushes the chips up.
- **When the list is longer than the screen** (sideways iPhone, five players): with glass
  in a bottom bar, rows show above and below the floating capsule. With a solid button in
  `safeAreaBar`, the system draws a full-width band behind it and a blur of the row beneath
  leaks out. Today's layout stops the list cleanly at the button.
- **Cost:** glass makes all 17 store screenshots and the page header out of date, and adds a
  second look to keep for iOS 17 and 18.
- **Recommendation: stay solid.** The toolbar, sheet and alerts already get glass from the
  system, which is where Apple's guidance puts it.

If the user chooses glass, it needs a short follow-up spec (capsule or 16pt shape, the
switched-off state, bar spacing, Start Fresh beside it, Increase Contrast and Reduce
Transparency captures) before it is built.

## Coverage

| Condition | Result |
|---|---|
| Light | Setup and win are pixel-identical to the 1.7.1 captures below the status bar. Scoreboard and score entry differ only by iOS 27.2's own toolbar and sheet rendering, plus the chip name if choice 4 is accepted. |
| Dark | Captured: setup (empty and filled), scoreboard, score entry, win. |
| Dark + Increase Contrast | Captured: same five. |
| Reduce Transparency | Captured (scoreboard light and dark, score entry dark). The toolbar capsules turn solid (`#141414` dark, white light), so the tint gains contrast. The design adds no translucent surface. |
| Sideways iPhone | Captured: setup, scoreboard, win (paired actions with the 20% pill). |
| iPad | Captured: scoreboard, fitted score entry panel, win. |
| iPhone Duo, two pages | Captured with the stand-in fold: setup, scoreboard, score entry, win. Nothing in the fold, no control crossing it; no layout changed. |
| Easter egg | Captured: dark and dark + Increase Contrast. |

## Component Usage

- No new components and no new dependencies. `PrimaryButtonStyle`, `SkyjoChip`,
  `ScoreInputRow`, `PlayerRowView`, `FinalRankRow`, `StandingRowView` and the system
  toolbar are reused; only the colors they read change, plus the two dark rules in
  `PrimaryButtonStyle`.
- One home for each new value in `Theme.swift`; no view hardcodes a hex or a system card
  color.

## Design Tokens Applied

- Fill: `Theme.brand` / `Theme.brandHighContrast`: main buttons, Close, indigo avatar.
- Tint: `Theme.brandTint` / `Theme.brandTintHighContrast`: setup title, toolbar tint,
  Round N heading, win headline, hero gradient (7%), Start Fresh text and pill (10% light,
  20% dark), winner's row (18%), focus outline, dark Increase Contrast button outline.
- Card: `Theme.card`: player list, Add Player, standings, score rows, chips, final
  standings, Easter egg card.
- Player: `playerColor` / `playerTextColor` for avatar and dot fills (unchanged);
  `playerTint` for the chip outline and wash and the empty avatar.
- Radii, type, spacing, shadows (6% black, invisible on dark and left as is): unchanged.
- `brand.md`'s `brandLight` (`#5B50D6`) is not used in code and is only 3.56:1 on black; it
  is not the dark tint.

## Interaction Notes

- Nothing new to tap, no new states beyond the dark look of a switched-off button.
- Appearance and contrast changes are live system changes; the tokens resolve on their own.
- All open windows share one session as before; nothing here is per-window state.

## Motion Spec

Nothing new moves, and nothing existing changes.

- Primary button press: ease-in-out, 100ms, scale 0.985, origin centre, reduced-motion → none, SwiftUI (existing).
- Chip select (outline, wash, dot): ease-in-out, 120ms, origin chip, reduced-motion → none, SwiftUI (existing; the name no longer changes color under choice 4).
- Focus outline: ease-in-out, 100ms, origin row, reduced-motion → none, SwiftUI (existing).
- Start Game switching on or off: the fill and label change with no added animation, as today.

## Content Notes

- No new or changed wording, visible or VoiceOver. Nothing to add to `Localizable.xcstrings`.
- Accessibility: Increase Contrast variants everywhere brand or player color appears, now in
  dark as well as light. Touch targets, Dynamic Type behavior and VoiceOver labels are
  untouched.

## App Store screenshots that stop matching

- `iphone-6.9-1320x2868/05-standings-dark.png`: yes, in every case. It shows the old
  toolbar color and no card.
- `02-score-entry` in all four sets (iPhone 6.9, iPad 13, Duo outer, Duo inner sideways):
  only if choice 4 is accepted (David's chip name is teal in them).
- No other light-mode screenshot and not the product page header, while the buttons stay
  solid. All 17 and the header if glass is chosen.
- Independent of this work: iOS 27.2 draws End Game and Undo in a heavier weight than the
  iOS 27.0 the scoreboard shots were captured on.

## Decisions touched

- **System toolbar and grabber (2026-09-26): kept.** Only the tint value changes.
- **App Store screenshots are one family (2026-10-29): touched.** Retake the dark one with
  the existing tools; the score-entry four depend on choice 4.
- **Standard palette left as is at normal contrast (`PRODUCT_CONTEXT.md`): kept and
  narrowed.** Fills are untouched. Under choice 4, names stop being written in player
  colors, so the note then applies to avatar fills and outlines only.
- **iPhone Duo two-page layouts and fold rules (2026-10-23): kept.**
- For the record keepers after the build: `CLAUDE.md` Styling needs the fill/tint rule and
  `Theme.card`; `brand.md`'s token table needs the two dark tint values;
  `ACCESSIBILITY.md`'s Increase Contrast paragraph should say dark mode is covered.

## Not verified, and noticed but left alone

- A physical device (OLED black), iOS 17 and 18, and a real open iPhone Duo.
- Glass with Increase Contrast, Reduce Transparency or switched off (not recommended, so
  only its normal state was captured).
- Left alone because the player palette is out of scope: in dark with Increase Contrast,
  avatars use the high-contrast palette that was tuned against white; some chip outlines
  are under 3:1 (orange 2.3 on white, blue 2.7 on dark, 2.3 with Increase Contrast).
- Left alone because it is not brand or card color: the "Enter at least 2 names to start"
  line uses the tertiary label color, about 1.7:1 in light and 2.2:1 in dark.

---

# Polish round

**Status: all seven fixes accepted by the user on 2026-12-24 ("fix them all"). Build P1 to
P7.** Where an item offered a choice, the recommended option is the one to build: **P3 in
its recommended version** (a line role for every player, not the smaller version) and
**P4 option A** (the ring; no fill or letter changes). P6 covers both the status line and
the crown. The "Looked at and left alone" list stays left alone. The store screenshots the
accepted items put out of date (12 of 17, plus the product page header) are rebuilt as part
of this build.

Raised at release sign-off: "Do we need to fix anything else, like that card? We are not in
a rush. Lets get this right and make sure it is polished."

Seven fixes, each independent of the others. The sections above stay approved; where a
polish item replaces a line above, it says so.

**How it was checked.** "Today" is the working tree as built for 1.7.2 (the approved
round-one design), copied outside the repo with the store tooling's demo hooks. "Proposed"
is a second copy with each fix behind its own switch, so every fix was captured alone and
all together. iPhone 17 Pro Max upright and sideways, iPad Pro 13-inch (M5) upright, and
iPhone Duo in a 951×669pt resized window with the stand-in fold, all on iOS 27.2, in light,
dark, and both with Increase Contrast. The Easter egg was also captured with Reduce
Transparency. Colors were sampled from the captures; ratios are WCAG 2.1 contrast. With
every fix on, a pixel comparison against today's build shows differences only where a
color was meant to change, on every screen and layout: nothing moves.

## Summary

| # | What | Fix | Before → after | Who decides |
|---|------|-----|----------------|-------------|
| P1 | Easter egg card, dark | Raised fill, hairline, dimmed backdrop | edge 1.0 → 1.8 | Recommended fix |
| P2 | "Enter at least 2 names to start" | Label color at 60% | 1.7 → 5.5 light, 2.2 → 7.4 dark | Recommended fix |
| P3 | Outline on the selected chip | New line role per player | weakest 1.3 → 3.5 | **User's call**, recommended |
| P4 | Avatars, dark + Increase Contrast | Ring in the line color | edge 1.2–3.1 → 3.5 or better | **User's call**, ring recommended |
| P5 | Letter on sky and yellow avatars, dark | Fixed black letter | 1.3 → 15.9, 2.3 → 9.1 | Recommended fix (found in sweep) |
| P6 | Green words and crown, light | Text-grade green | 2.0 → 4.6 | Recommended fix, costs screenshots |
| P7 | Amber words, light | Text-grade amber | 2.3 → 4.6 | Recommended fix, costs screenshots |

No new wording, no new surface or capability, no layout change. Main buttons stay solid.
Avatar fills at normal contrast are untouched by every recommended option.

## P1. Easter egg card in dark mode

**Problem.** `Theme.card` on the `.ultraThinMaterial` backdrop: the card is `#1C1C1E` and
the blur renders `#1D1D1C` beside it, 1.01:1. Above the card, where the player list shows
through, the blur is `#303131`, lighter than the card. The shadow does nothing on dark.
With Reduce Transparency the backdrop is flat `#212123` and the card is 1.06:1 (1.03:1
with Increase Contrast as well).

**Fix, dark mode only. Light mode is pixel-identical to today.**

- `Theme.swift`: add `Theme.cardRaised`, "a card that floats over other content". Light:
  `secondarySystemGroupedBackground` (same as `Theme.card`). Dark:
  `tertiarySystemGroupedBackground` (`#2C2C2E`, `#363638` with Increase Contrast). Build it
  as one dynamic color that resolves the system color for the current traits, so iOS keeps
  supplying the Increase Contrast values.
- `EasterEggOverlay.swift`:
  - Card: `.background(Theme.cardRaised)` in place of `Theme.card`.
  - Card: after the clip, in dark only, overlay
    `RoundedRectangle(cornerRadius: 22).strokeBorder(Color(.separator), lineWidth: 1)`.
    It renders `#404043` on the card (`#454548` with Increase Contrast).
  - Backdrop: in dark only, `Color.black.opacity(0.35)` over the material, covering the
    same area (it ignores the safe area with the material and fades with it).
  - Shadow, radius 22, padding, Close button and its dark Increase Contrast outline: as
    they are.

**Measured (card or hairline against the backdrop next to it).**

| | Today | Proposed card | Proposed hairline |
|---|---|---|---|
| Dark, sides | 1.01 | 1.33 | 1.80 |
| Dark, top (list behind) | card darker than blur | 1.17 | 1.58 |
| Dark, below | 1.03 | 1.37 | 1.84 |
| Dark + Increase Contrast, sides | 1.09 | 1.54 | 1.95 |
| Dark + Increase Contrast, top | card darker than blur | 1.32 | 1.67 |
| Dark + Reduce Transparency | 1.06 | 1.31 | 1.76 |
| Dark + both | 1.03 | 1.51 | 1.90 |

Lighter alternative, not recommended: raised fill and hairline without the dim. Sides
1.22 (card) and 1.67 (hairline); top 1.03 and 1.31, so only the hairline holds there.

**Other cards on a material: none.** `.ultraThinMaterial` appears once in the app, in
`EasterEggOverlay`. Every other `Theme.card` sits on `systemGroupedBackground` (setup,
scoreboard, win) or on the score sheet's opaque `systemGroupedBackground`. The toolbar
capsules are system glass, not cards. This replaces "Easter egg card: `Theme.card`" above.

## P2. Setup status line, not-ready state

`GameSetupView.statusText`, when `!gameState.canStart`: replace `Color(.tertiaryLabel)`
with `Color(.label).opacity(0.6)`, and `0.75` when `colorSchemeContrast == .increased`.
Give it a home in `Theme.swift` (for example `Theme.hintText` / `hintTextHighContrast`).
Font, size, position and the string are unchanged.

| | Today | Proposed |
|---|---|---|
| Light (`#F2F2F7`) | 1.70 (`#BCBCC1`) | 5.54 (`#616163`) |
| Dark (black) | 2.23 (`#464649`) | 7.37 (`#999999`) |
| Light + Increase Contrast (`#EBEBF0`) | 4.08 | 9.42 (`#3B3B3C`) |
| Dark + Increase Contrast | 5.42 | 11.42 (`#BFBFBF`) |

Alternative, not recommended: `Color(.secondaryLabel)`, the grey the subtitle uses. System
managed, but 3.29 in light (6.36 dark, 5.33 and 8.48 with Increase Contrast).

## P3. Outline on the selected "who ended the round" chip (user's call)

**Problem.** The outline is `playerTint`, which is the avatar fill color. Several fills
cannot work as a 1.5pt line: on the white card orange 2.25, sky 2.31, yellow 1.32 (pink is
3.06 against the card but 2.78 against its own wash); on the dark sheet card blue 2.69;
with Increase Contrast in dark blue 2.33 and vermillion 3.12 (2.84 against its wash).

**Recommended: a line role, separate from the fill. No avatar fill changes.**

- `Theme.swift`: add `Theme.playerLine(at:highContrast:)`, "a player's color as a line or
  small glyph on a card". Position-indexed like the other player colors.
  - Index 0: `brandTint` / `brandTintHighContrast`, as `playerTint` does today.
  - Light, both contrasts: the existing high-contrast palette value for that index.
  - Dark, both contrasts: the standard palette value, except vermillion `#E66600`
    (0.902, 0.400, 0.000) and blue `#0092E4` (0.000, 0.573, 0.894).
- `ScoreEntrySheet.swift`, `SkyjoChip`: the selected outline uses `playerLine`. The wash
  stays `playerTint.opacity(0.1)` and the dot stays `playerColor`, so the chip keeps its
  warmth and only the line changes.
- `PlayerRowView.swift`: the digit in an empty avatar uses `playerLine`. Its wash stays
  `playerTint.opacity(0.15)`. (Orange digit on its wash in light: 2.00 → 4.88.)

| Outline vs card (vs its wash) | Light | Dark | Light + IC | Dark + IC |
|---|---|---|---|---|
| Indigo | 9.93, unchanged | 5.35, unchanged | 13.06, unchanged | 7.08, unchanged |
| Orange | 2.25 (2.08) → 5.49 (5.06) | 6.19, unchanged | 5.49, unchanged | 5.35, unchanged |
| Teal | 3.42 (3.05) → 5.35 (4.76) | 4.07 (3.64), unchanged | 5.35, unchanged | 3.52 (3.17), unchanged |
| Vermillion | 3.87 (3.42) → 5.45 (4.83) | 3.60 (3.25) → 4.16 (3.75) | 5.45, unchanged | 3.12 (2.84) → 3.60 (3.28) |
| Blue | 5.19 (4.52) → 7.36 (6.41) | 2.69 (2.49) → 4.14 (3.83) | 7.36, unchanged | 2.33 (2.18) → 3.58 (3.35) |
| Pink | 3.06 (2.78) → 5.21 (4.73) | 4.55 (3.93), unchanged | 5.21, unchanged | 3.94 (3.43), unchanged |
| Sky | 2.31 (2.14) → 5.81 (5.39) | 6.04, unchanged | 5.81, unchanged | 5.23, unchanged |
| Yellow | 1.32 (1.28) → 5.07 (4.91) | 10.54, unchanged | 5.07, unchanged | 9.12, unchanged |

Every cell is 3:1 or better against both the card and the wash after the change. Cards:
white in light, `#2C2C2E` in the dark sheet, `#363638` with Increase Contrast.

**Smaller version, if the user wants to keep the store screenshots:** change only the
lines that fail today (light: orange, pink, sky, yellow; dark: blue, vermillion) and leave
teal, vermillion and blue in light on the fill color. Teal then stays 3.42 beside orange at
5.49, so the lines are uneven. No screenshot changes.

**Where a fill would have to change: nowhere.** Only one chip is selected at a time, so
line colors never need telling apart from each other; the dot inside the chip keeps the
player's real color.

## P4. Avatars in dark mode with Increase Contrast (user's call)

**Problem.** Filled avatars use the high-contrast palette, tuned against white. Against
the dark cards the fills measure: on the scoreboard card `#242426` indigo 1.56, orange
2.82, teal 2.90, vermillion 2.84, blue 2.11, pink 2.98, sky 2.67, yellow 3.06; on the
sheet card `#363638` 1.21, 2.20, 2.26, 2.21, 1.64, 2.32, 2.08, 2.38. Turning on Increase
Contrast makes the avatars harder to see than leaving it off.

**Option A, recommended: a ring. No fill changes, no letter changes.**

- When `colorScheme == .dark && colorSchemeContrast == .increased`, every **filled** avatar
  gets `Circle().strokeBorder(Theme.playerLine(at: index, highContrast: true), lineWidth: 1.5)`
  drawn inside its edge. On the 22pt dot inside a selected chip the width is 1pt.
- Sites: `PlayerRowView` (only when `isFilled`), `ScoringView` standing row,
  `ScoreEntrySheet` score row and the selected chip's dot, `WinView` standing row. One
  shared modifier in `Theme.swift` is the tidy way to keep the five in step.
- Ring against the card: scoreboard `#242426` indigo 9.10, orange 6.88, teal 4.53,
  vermillion 4.62, blue 4.60, pink 5.06, sky 6.71, yellow 11.72; sheet `#363638` 7.08,
  5.35, 3.52, 3.60, 3.58, 3.94, 5.23, 9.12. White letters stay 5.07 or better.
- It is the same language as the 1.5pt outline the main buttons already get in this mode.
- If P3 is declined, P4 still needs `playerLine` (or at least its dark values) for the
  ring to reach 3:1 for blue and vermillion.

**Option B, shown as the alternative: bright fills with black letters. This changes
fills**, in dark with Increase Contrast only: all eight avatars take the dark line colors
above as fills (indigo becomes `#C4C0FF`) and every letter becomes black. Fill against the
scoreboard card 4.53 or better, letters 6:1 or better. Five of the eight are the original
Okabe-Ito colors, but it departs from "fills stay put", flips the letter color, and moves
the first player off brand indigo.

Neither option affects normal contrast, light mode or any store screenshot.

## P5. Letters on the sky and yellow avatars in dark mode (found in the sweep)

**Defect.** `playerPalette` gives sky and yellow a `Color(.label)` letter so it is dark on
a light fill. In dark mode `.label` is white: white on yellow 1.32, white on sky 2.31.
Players seven and eight, at normal contrast, on setup, scoreboard, score entry, the
selected chip dot and final standings.

**Fix.** In `Theme.swift`, the letter color for those two palette entries is a fixed
`Color.black`. Light mode is unchanged (it is black there today). Black on yellow 15.88,
on sky 9.10. Rule for later: never put an adaptive text color on a fixed-color fill.

## P6. Green words and symbols in light mode (found in the sweep)

**Defect.** `Color(.systemGreen)` as footnote text on the light page background: "N
players ready" 1.99. The leader's crown on its wash 2.10. Dark is fine (10.39 and 7.46).

**Fix.** `Theme.swift`: add a text-grade green, `Theme.positiveText`. Light `#217D38`
(0.129, 0.490, 0.220); light with Increase Contrast `#175928` (0.090, 0.349, 0.157); dark
stays the system green in both contrasts. Follow the existing token pattern (a pair with a
`HighContrast` variant picked from `colorSchemeContrast`); my scratch build used one
dynamic color keyed on the contrast trait and the pixels are the same either way.

- `GameSetupView.statusText`, ready state: `positiveText`. Light 1.99 → 4.64; light with
  Increase Contrast 3.82 → 7.08.
- `ScoringView`, leader crown: `positiveText`. Light 2.10 → 4.89; light with Increase
  Contrast 4.15 → 7.68.
- Not changed: the leader row's wash, the Add Player circle, anything in dark.

The two uses are separable if the user wants the status line without the crown.

## P7. Amber words in light mode (found in the sweep)

**Defect.** `Color(.systemOrange)` as text on a white card: the "×2 → N" doubling preview
2.31 at footnote size, and totals at or above `GameSession.dangerThreshold` 2.31 (large
bold, so the bar is 3:1 and it still fails). Dark is fine (6.24 and 7.62).

**Fix.** `Theme.swift`: add a text-grade amber, `Theme.cautionText`. Light `#BC5800`
(0.737, 0.345, 0.000); light with Increase Contrast `#8F4300` (0.561, 0.263, 0.000); dark
stays the system orange. Same token pattern as P6.

- `ScoreEntrySheet`, doubling preview: `cautionText`. Light 2.31 → 4.63; light with
  Increase Contrast 4.55 → 7.07.
- `ScoringView.totalColor`, `.approaching`: `cautionText`. Same numbers.
- Not changed: bust red (3.57 on large bold numbers in light, passes), negative-score red.

## Looked at and left alone (my view in each case: leave)

- `.secondary` text on the light page background (subtitle, section headings, captions,
  sheet instructions): 3.29, the system's own value; 5.33 with Increase Contrast. Lifting
  it would change every light screenshot. Option only, not recommended.
- Placeholder "Player 1" (1.72 light, 2.48 dark): system placeholder color, meant to look
  empty.
- Indigo avatar on a dark card at normal contrast: fill edge 1.71 (1.40 in the sheet),
  white letter 9.93. A ring for one player only would be inconsistent.
- White letters on orange, teal and pink fills at normal contrast: the standing palette
  decision.
- Leader row wash in light (`systemGreen` 7%): very soft; position and crown carry it.
- Switched-off main button in light: approved in round one; disabled controls are exempt.
- Second chip row partly under the keypad on a tall iPhone: the list's scroll cue, and it
  is in the store screenshots.

## Per-view change list (for whichever items are accepted)

- `Theme.swift`: `cardRaised` (P1); hint text token (P2); `playerLine` (P3, P4); avatar
  ring modifier (P4); black letter for sky and yellow (P5); `positiveText` (P6);
  `cautionText` (P7).
- `EasterEggOverlay.swift`: P1.
- `GameSetupView.swift`: P2, P6.
- `PlayerRowView.swift`: P3 (digit), P4 (ring when filled).
- `ScoreEntrySheet.swift`: P3 (chip outline), P4 (row avatar and selected dot), P7.
- `ScoringView.swift`: P4, P6 (crown), P7 (approaching total).
- `WinView.swift`: P4.
- No model, layout, localization or motion change. No test needs to change; nothing here
  is logic.

## Motion Spec (polish round)

Nothing new moves, and nothing existing changes.

- Easter egg backdrop dim: fades with the material it sits on, ease-out, 200ms, full screen, reduced-motion → none, SwiftUI (existing transition).
- Easter egg card: ease-out, 200ms, scale 0.9 from the top of its page plus opacity, reduced-motion → none, SwiftUI (existing).
- Chip select, focus outline, status line change: as specified above, unchanged.

## Content Notes (polish round)

No new or changed wording, visible or VoiceOver. Nothing to add to `Localizable.xcstrings`.
The ring and hairline are decorative and sit inside elements that are already hidden from
VoiceOver or already labelled.

## App Store screenshots each item would put out of date

Four were already rebuilt for this release (iPhone dark standings; score entry for iPhone,
iPad and Duo inner sideways).

- **P1, P2, P4, P5: none.** None of those states is in a screenshot.
- **P3 (recommended version): three.** `02-score-entry` in `iphone-6.9-1320x2868`,
  `ipad-13-2064x2752` and `iphone-duo-inner`: David's teal outline goes from `#009E73` to
  `#007A59`. The Duo outer score-entry shot has no chip in view. Smaller version: none.
- **P6: eight, plus the product page header.** Status line: `04-setup` in all four sets.
  Crown: `01-standings` in all four sets, and `header/product-page-header-3840x1646.png`
  (and its alternative), which can be replaced on the live version.
- **P7: four.** `02-score-entry` in all four sets ("×2 → 14").
- **Never affected:** `03-final-standings` in all four sets and
  `iphone-6.9-1320x2868/05-standings-dark.png`.
- Everything accepted: 12 of 17 screenshots and the header, all from the existing capture
  and compose tools.

## Decisions touched (polish round)

- **Standard palette left as is at normal contrast (`PRODUCT_CONTEXT.md`): kept** by every
  recommended option. Only P4 option B changes fills, and only in dark with Increase
  Contrast.
- **"Light mode keeps every color it has today" (this document, round one): narrowed** by
  P2, P3, P6 and P7, each a legibility defect that exists in light mode.
- **App Store screenshots are one family (2026-10-29): touched** by P3, P6 and P7 as listed.
- For the record keepers after the build: `CLAUDE.md` Styling needs the line role, the two
  text-grade status colors, "no adaptive text color on a fixed-color fill", and "check a
  card against every backdrop it sits on, materials included"; `brand.md`'s token table
  needs the new values; `ACCESSIBILITY.md` can say avatars are ringed in dark with
  Increase Contrast if P4 A is taken.

## Not verified (polish round)

- A physical device. The blur behind the Easter egg card is the thing most likely to look
  different on a real screen.
- iOS versions other than 27.2.
- A real open iPhone Duo (resized window with a stand-in fold, as before), iPad sideways,
  and the Duo outer screen. No layout changed.
- A color-vision simulation of the line colors.
- P4 option B was captured on setup, scoreboard, score entry and final standings on iPhone
  only, since it is not the recommendation.

## P4 addendum: rings on highlighted rows

**Status: follow-up to P4, waiting to be built.** Per the coordinator, the user accepted
all seven polish items (P3 in its recommended version, P4 option A), they are built in the
working tree, and the Tester measured every number above as exact. The Tester then
calculated that the teal ring falls just under 3:1 on the winner's highlighted row. P4
measured rings against the plain cards only; this addendum covers every backdrop a filled
avatar sits on.

**How it was checked.** The built working tree, copied outside the repo with the store
tooling's demo hooks plus a switch to rotate player colors (so each color can be the
leader, the winner and the chosen chip). iPhone 17 Pro Max, iOS 27.2, dark with Increase
Contrast. Every number in the two tables below is sampled from a capture.

### Every ring, every backdrop (dark + Increase Contrast, as built)

| Ring | Plain card `#242426` (setup, scoreboard, win) | Leader row `#27312B` | Winner row `#41404D` | Sheet card `#363638` | Chip dot on its wash |
|---|---|---|---|---|---|
| Indigo `#C4C0FF` | 9.10 | 7.90 | 5.97 | 7.08 | 5.66 |
| Orange `#E69F00` | 6.88 | 5.98 | 4.51 | 5.35 | 4.49 |
| Teal `#009E73` | 4.53 | 3.93 | **2.97** | 3.52 | 3.17 |
| Vermillion `#E66600` | 4.62 | 4.01 | 3.03 | 3.60 | 3.28 |
| Blue `#0092E4` | 4.60 | 3.99 | 3.02 | 3.58 | 3.35 |
| Pink `#CC79A7` | 5.06 | 4.40 | 3.32 | 3.94 | 3.43 |
| Sky `#56B4E9` | 6.71 | 5.83 | 4.41 | 5.23 | 4.38 |
| Yellow `#F0E442` | 11.72 | 10.18 | 7.69 | 9.12 | 7.08 |

One case is under 3:1: **the teal ring on the winner's row, 2.97** (the Tester's figure,
now confirmed from a capture). It shows when the third player wins or ties for the win.
The winner's row is the lightest backdrop an avatar ever sits on, which is why it alone
fails. Vermillion (3.03) and blue (3.02) pass there, narrowly.

Backdrops that do not apply: the red wash on a setup row with a missing name only appears
while the avatar is empty (`isFilled` and `showError` are opposites), and the Easter egg
card has no avatar.

### The fix: one value, dark with Increase Contrast only

`Theme.swift`, `Theme.playerLine(at:highContrast:)`: for position 2 (teal), when
`highContrast` is true, the dark value becomes **`#00A578`**
(`UIColor(red: 0.000, green: 0.647, blue: 0.471, alpha: 1)`). Nothing else changes:

- Teal's dark value at normal contrast stays `#009E73`. Its light value stays `#007A59`.
- No view changes. The ring already asks for `highContrast: true`, and the chip outline
  and the empty-avatar digit already pass the environment's contrast setting.
- Avatar fills, letters, layout, wording, light mode and normal contrast are untouched.

| Teal line, dark + Increase Contrast | Built `#009E73` | Fixed `#00A578` |
|---|---|---|
| Ring on the winner's row `#41404D` | **2.97** | **3.22** |
| Ring on the leader row `#27312B` | 3.93 | 4.26 |
| Ring on a plain card `#242426` | 4.53 | 4.91 |
| Ring on the sheet card `#363638` | 3.52 | 3.82 |
| Ring on the chosen chip's dot, against the wash `#31403E` | 3.17 | 3.44 |
| P3 chip outline, against the sheet card | 3.52 | 3.82 |
| P3 chip outline, against its wash | 3.17 | 3.44 |
| Empty-avatar digit on its wash `#1F3632` | 3.76 | 4.08 |

The same value drives the P3 outline and the empty-avatar digit in this mode, so both get
slightly stronger; neither was failing. This amends the P3 line "Dark, both contrasts: the
standard palette value": teal is now the exception with Increase Contrast.

**What it touches.** One line in `Theme.swift`. No App Store screenshot: none of the 17
or the header is dark with Increase Contrast. A pixel comparison with the fix switched on
and off shows no difference at all in dark at normal contrast (score entry, setup, final
standings), in light, or in light with Increase Contrast; in dark with Increase Contrast
the only pixels that change are the teal ring, the teal chip outline and its dot's ring,
and the teal digit.

**Why this and not something else.** `#00A578` is the same hue and saturation as the
teal it replaces, a shade lighter; side by side the two are hard to tell apart. The exact
threshold is `#009F73` (3.01), which leaves no room for rounding, so I took the next small
step to 3.2, the same headroom the lifted blue and vermillion were given in P3. Softening
the winner's row, or giving highlighted rows their own ring color, would change approved
round-one values or add a second rule for one color.

**Vermillion and blue on the winner's row: left as built.** They pass (3.03 and 3.02).
If anyone later wants the same 3.2 headroom there, the values for dark with Increase
Contrast only would be vermillion `#ED6900` (0.929, 0.412, 0.000) and blue `#0097EB`
(0.000, 0.592, 0.922), each 3.21 on the winner's row. Those two figures are calculated,
not captured, and I am not recommending the change.

### Not verified (addendum)

- A physical device, and iOS versions other than 27.2.
- iPad, iPhone Duo and sideways iPhone were not re-captured for this addendum. Captures
  from the polish round's scratch build (same ring values) show the same two backdrops
  there, `#242426` and `#363638`, on setup, scoreboard and score entry, so I expect the
  same numbers. The winner's row on those layouts was not sampled; it is the same view and
  the same wash.
- A tie for the win was not captured. Each tied winner gets the same row wash, so the
  figures in the winner's row column apply.
