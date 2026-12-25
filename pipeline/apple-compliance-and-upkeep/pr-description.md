## Apple Compliance and Upkeep (1.7.2, build 13)

### What this does
Makes the app readable in dark mode. Brand-colored words, tints and outlines get a lighter
indigo on dark backgrounds, and cards now stand off the background. It also tightens the
automated build check, stops publishing two personal Xcode files, and works out the final
standings once per update instead of once per row. A polish round then fixed seven places where words,
outlines or cards were still hard to see.

- **Colors (`Theme.swift`, all views).** `Theme.brand` stays the fill behind white words. The new
  `Theme.brandTint` (`#9A94FF` in dark, `#C4C0FF` with Increase Contrast) is for words, tints,
  outlines and washes. `Theme.card` is the system grouped card color. `Theme.playerTint` colors a
  player's washes, and `Theme.playerLine` their lines and small glyphs.
- **Main buttons** stay solid. In dark mode a switched-off button has a 50% fill and label, and
  Increase Contrast adds a 1.5pt outline.
- **Selected "who ended the round" chip:** the name is in normal text color for every player.
- **`GameSession.outcome`** returns standings, winners and the tie-break flag from one calculation.
  `WinView` reads it once; `winners` and `wasTieBroken` now read from it too.
- **CI:** read-only token, `actions/checkout` pinned to the v5.1.0 commit, credentials not kept
  after checkout, built with Xcode 27.2.
- **Repo:** two `xcuserdata` files are no longer tracked. They stay on disk and in past history.
- **Store screenshots:** 13 of the 17 images, both product page headers and their raw captures
  replaced.

**Polish round** (P1 to P7 in `design-refinement.md`). Colors only: no layout, wording, model or motion
change.

- **P1, Easter egg card, dark:** `Theme.cardRaised`, a 1pt separator hairline, and a 35% black dim over
  the blur.
- **P2, "Enter at least 2 names to start":** `Theme.hintText`, the label color at 60% (75% with Increase
  Contrast).
- **P3, selected chip outline and the number in an empty avatar:** `Theme.playerLine`, a line color per
  player, separate from the avatar fill.
- **P4, filled avatars, dark with Increase Contrast:** a ring in the line color, 1.5pt (1pt on the chip
  dot), from one shared modifier, `avatarRing`. Fills and letters are unchanged.
  In this mode teal's line color is `#00A578`, so its ring reaches 3.22 on the winner's row (it was 2.97).
- **P5, sky and yellow avatars:** a fixed black letter. It was the label color, which turned white in
  dark mode.
- **P6, "N players ready" and the leader's crown:** `Theme.positiveText`, darker in light mode only.
- **P7, "×2 → N" and totals from 85 to 99:** `Theme.cautionText`, darker in light mode only.

### How to test
See `how-to-see.md` in this folder.

### Verification
- **Tests:** 74 of 74 passed on iPhone 17, iOS 27.2, with Xcode 27.2 (27B52), signing disabled. No
  test added; the tie-break test gained one assertion covering `outcome`.
- **Release build:** succeeded from a copy with no `xcuserdata`, so the scheme still resolves
  without the untracked files. The built app reports 1.7.2 (13).
- **CI:** the workflow file parses, and the published runner image list shows Xcode 27.2 (27B52) and an
  iPhone 17 simulator on iOS 27.2. **The workflow itself has not run**; that needs a push.
- **Light mode, before the polish round:** before and after captures on iPhone 17 Pro Max (iOS 27.2) are pixel-identical for
  setup, scoreboard and win. Score entry differs only in the selected chip's name.
- **Dark, and dark with Increase Contrast:** captured setup (empty and filled), scoreboard, score
  entry with the indigo player selected, and win. The Easter egg card was captured with Increase
  Contrast only.
- **Other layouts, dark:** sideways iPhone (scoreboard, win), iPad Pro 13-inch score entry (iOS
  27.0), and iPhone Duo two-page scoreboard (iOS 27.1).
- **Contrast, from colors sampled in those captures:**

  | Where | Dark | Dark, Increase Contrast |
  |---|---|---|
  | Title and headline on black | 8.05 | 12.33 |
  | End Game and Undo on the toolbar | 6.25 | 10.01 |
  | Focus and indigo chip outline on the sheet card | 5.35 | 7.08 |
  | Empty indigo avatar digit | 5.08 | not measured |
  | Start Fresh on its pill | 6.23 | not captured |

- **Build override used for captures:** scratch copies outside the repo, with the store tooling's
  demo-data patch. The verification copy also had launch switches to open the Easter egg card and
  choose the selected chip. The Duo captures use the stand-in 24pt fold in a resized window, not a
  real pose. Orientation settings were the shipped ones.
- **Screenshots:** before changing anything, the compositor reproduced all existing images byte for
  byte. The new light captures differ from the old ones only in the chip name; the dark one only in
  the toolbar words and the standings card.

**Polish round**

- **Tests and builds:** 74 of 74 passed again on the final source (iPhone 17, iOS 27.2, Xcode 27.2). The
  Release build succeeded and reports 1.7.2 (13). No test was added or changed.
- **Before and after:** 128 pairs of captures on iOS 27.2: iPhone 17 Pro Max upright and sideways, and
  iPad Pro 13-inch upright, in light, dark, and both with Increase Contrast. They cover setup,
  scoreboard, score entry, win and the Easter egg, plus the Easter egg with Reduce Transparency on
  iPhone. Differences appear only where a color was meant to change, with two exceptions: the
  Wi-Fi symbol in the iPad's status bar in one pair, and a shift of up to 3 levels out of 255 in the
  light Easter egg blur, because the darker setup words sit behind it.
- **Contrast, from colors sampled in those captures:**

  | Where | Before | After |
  |---|---|---|
  | Easter egg hairline against the backdrop at its sides, dark | 1.01 (no hairline) | 1.81 |
  | Same, with Increase Contrast | 1.11 (no hairline) | 1.96 |
  | Same, with Reduce Transparency | 1.05 (no hairline) | 1.78 |
  | "Enter at least 2 names to start", light / dark | 1.70 / 2.23 | 5.54 / 7.37 |
  | Weakest selected chip outline on its card, any mode | 1.32 | 3.58 |
  | Weakest avatar edge on a plain or sheet card, dark with Increase Contrast | 1.21 | 3.58 |
  | Sky / yellow letter, dark | 2.31 / 1.32 | 9.10 / 15.88 |
  | "N players ready" / crown, light | 1.99 / 2.10 | 4.64 / 4.89 |
  | "×2 → N" and totals from 85 to 99, light | 2.31 | 4.63 |

- **Build override used for captures:** scratch copies outside the repo with the store tooling's
  demo-data patch. The before and after copies also had launch switches for eight players, later rounds,
  the player who ended the round, and the Easter egg. Orientation settings were the shipped ones.
- **Screenshots:** the compositor again reproduced every existing image byte for byte first. All 18
  screens were then retaken. 12 screenshots and both headers changed, in the crown, status line,
  doubling note and chip outline only. Sizes, captions and device positions are the same. The four
  final standings shots and the dark standings shot are byte-identical.

### Notes for reviewer
- The closed iPhone Duo score-entry screenshot changed only in the polish round (the doubling note). Its
  chips are scrolled out of view.
- Store captures were taken on the same iOS versions as the rest of the set (27.0, and 27.1 for Duo),
  so toolbar text weight matches its neighbors.
- Not checked: a physical device, iOS 17 and 18, a real open iPhone Duo. For the polish round, also iPad
  sideways, and dark mode on iPhone Duo.
- Still to do at ship time: the two age rating answers, which need the developer's sign-off, and
  What's New text for 1.7.2, which needs a redraft to match this build and then the user's approval.
