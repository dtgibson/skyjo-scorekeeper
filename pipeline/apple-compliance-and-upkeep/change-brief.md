# Change Brief — Apple Compliance and Upkeep

## What is changing
1. **Apple's declaration (App Store Connect only, no code):** answer "no" to the two new age rating questions, Shared Location and Dating and Relationships. Both are blank today.
2. **Dark-mode legibility (`Theme.swift`, all files in `Views/` that use brand color or card fills):** give the brand color a dark-mode variant for text, tints and outlines, in normal and Increase Contrast; make cards stand apart from the background.
3. **Pinned main buttons (`GameSetupView`, `ScoringView`, `ScoreEntrySheet`, `WinView`):** the Designer decides whether they adopt the system Liquid Glass button style, and whether lists fade under them with the system scroll edge effect. iOS 26+ only, today's look as the fallback.
4. **CI (`.github/workflows/pipeline.yml`):** the saved idea, **in scope**: `permissions: contents: read`, `actions/checkout` pinned to a commit SHA, `persist-credentials: false`. Point `DEVELOPER_DIR` at the Xcode this release ships with (27.2 is installed locally) instead of deleting it.
5. **Repo hygiene:** stop tracking the two `xcuserdata` files under `SkyjoScorekeeper.xcodeproj`; they publish local folder paths and are already ignored by rule.
6. **Efficiency (`GameSession.swift`, `WinView.swift`):** work out standings and winners once per screen update, not once per row. Small tidy-up; no speed problem was measured.
7. **Release:** version and build bump in `project.pbxproj` for items 2, 3 and 6 (suggest 1.7.2, build 13).

## Why now
- Apple requires both declarations from **all apps by January 12, 2027**, and with any app update before then. Source: https://developer.apple.com/news/?id=yxkh08us (details in `research-notes.md`).
- The user asked for a security, efficiency and Liquid Glass pass since 1.7.1, which is now live.
- The dark-mode capture from the last release shows End Game and Undo in dark indigo on dark glass. Brand on black calculates to 2.1:1, and the Increase Contrast version is worse at 1.6:1 (WCAG asks for 4.5:1, or 3:1 for large text).
- The CI image now defaults to Xcode 27.1, but the local Xcode has moved to 27.2, so deleting the `DEVELOPER_DIR` line would leave CI behind the shipping Xcode.

## User-facing impact
- Dark mode: toolbar buttons, titles, the focus outline and cards become easier to see. Light mode colors stay as they are.
- Main buttons may look different on iOS 26 and later, if the Designer adopts the glass style.
- No new screens, actions, wording, permissions or saved data. The age rating should stay 4+.
- **Out of scope:** app icon rebuild, widgets, Live Activities, App Intents, Swift 6 mode, raising the iOS 17 minimum, save-file format or protection changes, glass on score rows or keypad keys, rewording section headers (36 languages), age-check features, rewriting git history.

## Design pass
**Needed.** Surfaces: setup, scoreboard, score entry sheet, win screen, and the Easter egg card where it shares the card fill.
- Settle first: the dark-mode brand color (normal and Increase Contrast), including a selected chip for the indigo player.
- Then: card fill against the background in dark mode.
- Then: whether the four pinned buttons use the glass style and a scroll edge effect, or stay solid. Apple advises using glass sparingly, so "stay solid" is a valid answer.
- Check light, dark, Increase Contrast, Reduce Transparency, sideways iPhone, iPad and the two-page iPhone Duo layout.
- Say which App Store screenshots no longer match. The dark-mode one will not.

## Decisions touched
- **CI selects Xcode 27.1 with `DEVELOPER_DIR` (2026-10-23): modified.** Same method, new version; its "delete once the image defaults to 27.1" note no longer fits. Still no `xcode-select`.
- **System toolbar and grabber (2026-09-26): kept.** Only the tint changes.
- **iOS 17.0 minimum, newer APIs behind `#available` (2026-09-26): kept.**
- **App icon, widgets, Live Activities, App Intents, Swift 6 out of scope (2026-09-26): kept.**
- **iPhone Duo two-page layouts and fold rules (2026-10-23): kept.** Any button change must hold on both pages.
- **App Store screenshots are one family (2026-10-29): touched** if screens change; rebuild with the existing tools.
- **Player palette left as is at normal contrast (`PRODUCT_CONTEXT.md`): kept**, except where indigo is used as text in dark mode.

## What done looks like
- App Store Connect reads back "no" for both questions before January 12, 2027, and before the new version is submitted.
- Brand-colored text meets 4.5:1 (3:1 for large text and outlines) in light and dark, with and without Increase Contrast, shown in fresh captures; light mode is otherwise unchanged unless the Designer chose it.
- CI passes on the shipping Xcode with read-only access and a pinned checkout, no `xcuserdata` is tracked, and all existing tests pass.
