# Decisions — Apple Compliance and Upkeep

## 2026-12-24 — Design review

The user reviewed the design mockup and approved it as presented ("this looks good, lets
build it"), which takes the recommended answer to each of the four open choices in
`design-refinement.md`:

1. Dark-mode brand tint is `#9A94FF`, and `#C4C0FF` with Increase Contrast. The fill behind
   white words stays `#3730A3`.
2. Cards use the system grouped card color.
3. The four pinned main buttons stay solid. No glass style, no scroll edge effect.
4. The selected "who ended the round" chip writes the name in normal text color for every
   player. This is the one light-mode change, and it puts the four score-entry App Store
   screenshots out of date along with the dark-mode one.

## 2026-12-24 — Release sign-off not given; back to design for a polish round

At the release sign-off the user did not confirm. Their answer: "You didn't show me the
wording. Do we need to fix anything else, like that card? We are not in a rush. Lets get
this right and make sure it is polished". Nothing was committed, pushed or sent to Apple.

The build goes back to The Designer for a polish round, then forward again through The
Engineer, The Tester and The Auditor before the sign-off is asked a second time. In the
round, all for the user's review before anything is built:

1. The Easter egg card's edge in dark mode (new in this build).
2. The faint "Enter at least 2 names to start" line on setup.
3. Faint outlines on some "who ended the round" chips.
4. Avatars in dark mode with Increase Contrast.
5. One more deliberate look across every screen for anything else at that level.

Items 3 and 4 touch the player colors, which an earlier decision left as they are, so each
is shown separately for the user to take or leave. The What's New wording for 1.7.2 is
still to be approved by the user; the draft is in `deployment-record.md`.

## 2026-12-24 — Polish round: all seven fixes accepted

The user reviewed the polish round and answered "fix them all". All seven fixes in the
`# Polish round` section of `design-refinement.md` are to be built:

1. Easter egg card in dark mode: raised fill, hairline, dimmed backdrop.
2. "Enter at least 2 names to start": normal text color at 60%.
3. Selected chip outline: a separate line color per player, the recommended version. Avatar
   fills are untouched.
4. Avatars in dark mode with Increase Contrast: option A, a thin ring. No fill or letter
   changes.
5. Black letter on the sky and yellow avatars in dark mode.
6. Text-grade green for "N players ready" and the leader's crown in light mode.
7. Text-grade amber for the doubling preview and totals from 85 to 99 in light mode.

Reading of "all" (the Guide's, stated to the user at the design gate): the user did not pick
between the options on items 3 and 4, so the Designer's recommended option is taken for
each. The seven items the Designer looked at and chose to leave alone stay as they are.

Cost accepted with this: 12 of the 17 App Store screenshots and the product page header are
rebuilt. The What's New wording for 1.7.2 will be redrafted to match what the build now
does, and is still the user's to approve at release sign-off.

## 2026-12-24 — Follow-up to fix 4: teal ring on the winner's row

After the polish round was built, The Tester found the new ring on the teal avatar at 2.97:1
against the winner's highlighted row in dark mode with Increase Contrast, just under the 3:1
the ring was designed to reach. The design had measured rings against the plain card only.

Routed back as a small correction rather than released as a known limitation, because the
user asked for the build to be right and polished. The Designer checked all eight rings
against every backdrop an avatar sits on and specified one change: teal's line color in dark
with Increase Contrast becomes `#00A578` (ring on the winner's row 2.97 to 3.22). Fills,
letters, layout, other modes and all App Store screenshots are unaffected. Vermillion (3.03)
and blue (3.02) pass on the same row and are left as built, on the Designer's advice. Details
are in `design-refinement.md`, "P4 addendum: rings on highlighted rows".

This was the Guide's call inside the already approved aim of fix 4; the user is told at
release sign-off.

## 2026-12-24 — Release sign-off given

The user confirmed the release of 1.7.2 (build 13) at the sign-off ("Confirm release"), which
covers: the commit and push to the public repository, creating 1.7.2 in App Store Connect,
answering "no" to both new age rating questions (Shared Location; Dating and Relationships)
as the developer's declaration, the upload of build 13 with the "no non-exempt encryption"
answer, replacing 13 screenshots and the product page header, and submitting for review
with automatic release on approval.

What's New text chosen by the user (the shorter of the two drafts): "Easier to read. Dark
mode has brighter titles and clearer cards, and small green and amber text is darker in
light mode."

## 2026-12-24 — Scope

- The saved idea to tighten the automated build checks is part of this build.
- The two age rating answers (Shared Location: no, Dating and Relationships: no) are the
  developer's declaration to Apple. They are entered in App Store Connect only on the
  user's explicit go-ahead.
