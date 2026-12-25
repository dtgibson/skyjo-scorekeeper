# Research Notes — Apple Compliance and Upkeep

Checked 2026-12-24.

## The location sharing and dating requirement
- **What:** the App Store Connect age rating questionnaire now asks whether the app includes *Shared Location* ("Sharing of real-world location with another person or group") and *Dating and Relationships* (dating or relationship connections between real people, or a romantic or sexual virtual companion).
- **Who and when:** "All apps must have these declarations completed by January 12, 2027." Also required when submitting an app update or changing the questionnaire. In App Store Connect since November 16, 2026.
- **Source:** https://developer.apple.com/news/?id=yxkh08us
- **Definitions:** https://developer.apple.com/help/app-store-connect/reference/age-ratings-values-and-definitions/
- **Where to answer:** Apps > the app > App Information > Age Ratings > Edit. Roles: Account Holder, Admin, App Manager or Marketing. https://developer.apple.com/help/app-store-connect/manage-app-information/set-an-app-age-rating/
- **This app today** (read-only App Store Connect API): 1.7.1 is Ready for Sale, rated 4+; `sharedLocation` and `datingAndRelationships` are both `null`.
- **No code part found:** the notice mentions no Info.plist key, privacy manifest entry or new build.
- **Not confirmed:** whether the live version's answers can be saved without creating a new version. The notice treats questionnaire edits and app updates as separate routes, which suggests yes. It doesn't say what happens after a missed deadline.

## Related, not in this build
- **Age assurance laws** (Texas in effect, California from January 1, 2027, others pending): https://developer.apple.com/support/age-assurance/ describes a Declared Age Range API. I did not establish whether a 4+ app with no accounts, purchases or data collection has any duty. That is a legal question for the developer.
- **Developer Program License Agreement** updated October 13, 2026, to be accepted by signing in: https://developer.apple.com/news/?id=17mwd36z. Acceptance status not checked.

## Tools and Liquid Glass
- Latest finals: Xcode 27.3 (December 14) and iOS 27.3.1 (December 21); iOS 27.4 is in beta. https://developer.apple.com/news/releases/
- My keyword search of the iOS 27.2, 27.3 and 27.4 beta release notes found no Liquid Glass change this app must adopt. Item 3 of the brief uses APIs from the iOS 26 SDK that the app hasn't adopted.
- Apple's guidance: custom control colors need light, dark and increased contrast variants; use standard glass button styles; use `safeAreaBar` for custom bars with content scrolling beneath; use glass sparingly. https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass
- iPhone Duo can place toolbar items on a vertical bar (`toolbarVerticalEdge`, `toolbarVerticalBehavior`). The last sideways captures show a normal horizontal bar. Look again when checking the Duo layout. https://developer.apple.com/documentation/updates/swiftui

## CI
- `xcode-27` image 20261216: default Xcode 27.1; 27.2 is at `/Applications/Xcode_27.2.app`, with an iPhone 17 simulator on iOS 27.2. Xcode 27.3 is there, but no iOS 27.3 simulator is listed. https://github.com/actions/runner-images/blob/main/images/macos/xcode-27-arm64-Readme.md
- `actions/checkout` commits: v5.1.0 `fbc6f3992d24b796d5a048ff273f7fcc4a7b6c09` (what `v5` resolves to now), v7.0.1 `3d3c42e5aac5ba805825da76410c181273ba90b1` (latest). Pinning v5.1.0 changes nothing else.

## App security read
- No network code, entitlements, permission prompts or third-party packages turned up in the source, build settings or the last security report.
- Stricter file protection for the saved game was considered and left out: a load while the device is locked would fail and look like "no saved game", for little gain on player names and scores.
