# My Stitch Addiction App Store / Google Play Asset Handoff

Date: 2026-06-21
App identity: My Stitch Addiction
Bundle/application ID: `com.yarnbarf.app`

## Summary

Jason supplied completed marketing artwork from:

```text
/Users/jason/Library/CloudStorage/OneDrive-ThreefoldSolutions/created_content/marketing/app_store
```

The assets have been incorporated into the live app checkout:

```text
/Users/jason/Library/CloudStorage/OneDrive-ThreefoldSolutions/created_content/yarn-barf/Crochet-Tool/crochet_tool
```

Prior active concept-art attempts were removed from the live `marketing/app_store/` area after being preserved in a timestamped archive.

## Live asset locations

### Store listing artwork

```text
marketing/app_store/icon/icon-1024.png
marketing/app_store/icon/android/icon-512.png
marketing/app_store/source/icon.svg
marketing/app_store/source/creative-board.html
marketing/app_store/screenshots/export.html
marketing/app_store/screenshots/ios_6_9/01-projects-home.png
marketing/app_store/screenshots/ios_6_9/02-project-detail.png
marketing/app_store/screenshots/ios_6_9/03-pattern-detail-making.png
marketing/app_store/screenshots/ios_6_9/04-stash-list.png
marketing/app_store/screenshots/ios_6_9/05-beta-welcome.png
marketing/app_store/screenshots/ios_6_9/06-beta-feedback.png
marketing/app_store/screenshots/google_play/01-projects-home.jpg
marketing/app_store/screenshots/google_play/02-project-detail.jpg
marketing/app_store/screenshots/google_play/03-pattern-detail-making.jpg
marketing/app_store/screenshots/google_play/04-stash-list.jpg
marketing/app_store/screenshots/google_play/05-beta-welcome.jpg
marketing/app_store/screenshots/google_play/06-beta-feedback.jpg
```

### Installed iOS launcher icon assets

The supplied icon artwork has been copied into:

```text
ios/Runner/Assets.xcassets/AppIcon.appiconset/
```

Mapping used:

| AppIcon file | Source file |
|---|---|
| `Icon-App-20x20@1x.png` | `marketing/app_store/icon/ios/icon-20.png` |
| `Icon-App-20x20@2x.png` | `marketing/app_store/icon/ios/icon-40.png` |
| `Icon-App-20x20@3x.png` | `marketing/app_store/icon/ios/icon-60.png` |
| `Icon-App-29x29@1x.png` | `marketing/app_store/icon/ios/icon-29.png` |
| `Icon-App-29x29@2x.png` | `marketing/app_store/icon/ios/icon-58.png` |
| `Icon-App-29x29@3x.png` | `marketing/app_store/icon/ios/icon-87.png` |
| `Icon-App-40x40@1x.png` | `marketing/app_store/icon/ios/icon-40.png` |
| `Icon-App-40x40@2x.png` | `marketing/app_store/icon/ios/icon-80.png` |
| `Icon-App-40x40@3x.png` | `marketing/app_store/icon/ios/icon-120.png` |
| `Icon-App-60x60@2x.png` | `marketing/app_store/icon/ios/icon-120.png` |
| `Icon-App-60x60@3x.png` | `marketing/app_store/icon/ios/icon-180.png` |
| `Icon-App-76x76@1x.png` | `marketing/app_store/icon/ios/icon-76.png` |
| `Icon-App-76x76@2x.png` | `marketing/app_store/icon/ios/icon-152.png` |
| `Icon-App-83.5x83.5@2x.png` | `marketing/app_store/icon/ios/icon-167.png` |
| `Icon-App-1024x1024@1x.png` | `marketing/app_store/icon/icon-1024.png` |

### Installed Android launcher icon assets

The supplied icon artwork has been copied into:

```text
android/app/src/main/res/mipmap-mdpi/ic_launcher.png      <- icon-48.png
android/app/src/main/res/mipmap-hdpi/ic_launcher.png      <- icon-72.png
android/app/src/main/res/mipmap-xhdpi/ic_launcher.png     <- icon-96.png
android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png    <- icon-144.png
android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png   <- icon-192.png
```

## Archive of previous active artwork

Previous active icon files and the prior concept-board attempt were preserved here before cleanup:

```text
marketing/_archive/20260621-193039-before-new-assets
```

Archived contents include:

```text
ios-AppIcon.appiconset/
android-mipmap/
prior-concepts/
```

The old active concept-board folder was removed from:

```text
marketing/app_store/concepts/
```

## Required verification before App Store / Play Console upload

1. Confirm all image dimensions with `sips` or equivalent.
2. Review screenshot content for truthful claims:
   - no marketplace
   - no broad social/community feed
   - no AI pattern-generation promise
   - no subscriptions/designer payouts unless actually implemented and ready
   - preserve approved beta bundle/application ID `com.yarnbarf.app` unless Jason explicitly approves a change
3. Confirm iOS icon renders in simulator/TestFlight after next build.
4. Confirm Android launcher icon renders after next Android build.
5. If store uploads reject alpha/transparency, re-export affected PNGs as opaque PNG-24 or JPEG.

## Product review - 2026-06-21

Verdict update: THR-43 replaced the active screenshot upload folders with
current Flutter app captures. The older `export.html` mockup source remains in
the repository as historical source artwork, but the active screenshots under
`marketing/app_store/screenshots/` now come from the Flutter capture harness.

Current active screenshot paths:

```text
marketing/app_store/screenshots/CAPTURE_README.md
marketing/app_store/screenshots/ios_6_9/01-projects-home.png
marketing/app_store/screenshots/ios_6_9/02-project-detail.png
marketing/app_store/screenshots/ios_6_9/03-pattern-detail-making.png
marketing/app_store/screenshots/ios_6_9/04-stash-list.png
marketing/app_store/screenshots/ios_6_9/05-beta-welcome.png
marketing/app_store/screenshots/ios_6_9/06-beta-feedback.png
marketing/app_store/screenshots/google_play/01-projects-home.jpg
marketing/app_store/screenshots/google_play/02-project-detail.jpg
marketing/app_store/screenshots/google_play/03-pattern-detail-making.jpg
marketing/app_store/screenshots/google_play/04-stash-list.jpg
marketing/app_store/screenshots/google_play/05-beta-welcome.jpg
marketing/app_store/screenshots/google_play/06-beta-feedback.jpg
```

## Final CMO screenshot order and listing-safe copy - 2026-06-22

Verdict: approved for store-upload ordering and listing-safe positioning under
the current release-candidate guardrails.

Use the same six-screenshot order for iOS and Google Play:

| Order | iOS upload file | Google Play upload file | Store-safe headline | Store-safe caption | Purpose |
|---|---|---|---|---|---|
| 1 | `screenshots/ios_6_9/01-projects-home.png` | `screenshots/google_play/01-projects-home.jpg` | Track Every WIP | Keep knitting and crochet projects organized with status, yarn, tools, and notes in one place. | Project tracking |
| 2 | `screenshots/ios_6_9/02-project-detail.png` | `screenshots/google_play/02-project-detail.jpg` | Pick Up Where You Left Off | Review project details, progress, and next-step notes before returning to a paused make. | Resume work |
| 3 | `screenshots/ios_6_9/03-pattern-detail-making.png` | `screenshots/google_play/03-pattern-detail-making.jpg` | Keep Pattern Context Close | Keep pattern notes, gauge, modifications, and making context attached to the project that needs them. | Pattern context |
| 4 | `screenshots/ios_6_9/04-stash-list.png` | `screenshots/google_play/04-stash-list.jpg` | Know What Yarn You Own | Record stash details like brand, colorway, weight, quantity, and project plans. | Stash organization |
| 5 | `screenshots/ios_6_9/05-beta-welcome.png` | `screenshots/google_play/05-beta-welcome.jpg` | Start With Your Making Workspace | Open into a focused project workspace built around real knitting and crochet workflows. | App identity |
| 6 | `screenshots/ios_6_9/06-beta-feedback.png` | `screenshots/google_play/06-beta-feedback.jpg` | Shape A Better Tracker | Share practical feedback from real projects so the app improves around maker workflows. | Beta research |

Rationale:

- The first three now match the PM/THR-27 conversion arc: project tracking,
  resuming work, and pattern context.
- Stash remains visible in the first four because yarn organization is a paid
  signal for high-intent makers, but it no longer delays pattern context.
- Beta-facing screens are kept after the core loop so the listing leads with
  shipped utility rather than process language.

Approved public listing metadata source:

```text
app-store-listing-copy-and-screenshot-headlines.md
```

Recommended listing copy remains present-tense and scoped to projects, yarn
stash, pattern notes, row/progress notes, and beta feedback. Do not add claims
about marketplace, broad social/community feed, AI generation, subscriptions,
designer payouts, rankings, pricing, testimonials, discounts, download CTAs,
Ravelry import/sync, competitor names, or top-rated/#1 status.

Exact commands recorded in `marketing/app_store/screenshots/CAPTURE_README.md`:

```bash
npx -y playwright install chromium
./scripts/capture_store_screenshots.sh
./scripts/verify_store_screenshots.sh
```

Verification passed for six iOS 6.9 screenshots at `1290 x 2796` and six Google
Play phone screenshots at `1080 x 1920`. Play screenshots are JPGs, avoiding the
previous alpha-channel concern.

Previous review below is retained for audit history.

Verdict before THR-43: not upload-ready yet.

What passed:

- Six iOS screenshots exist in the expected order folder and export at `1290 x 2796`.
- Six Google Play screenshots exist in the expected order folder and export at `1080 x 1920`.
- Store icon exports exist at `1024 x 1024` and Google Play icon export exists at `512 x 512`.
- Visible screenshot/source copy stays inside the RC-safe scope: no marketplace, no broad social feed, no AI pattern-generation promise, and no designer payout/subscription promise.

Blocking gaps before upload:

- The screenshot set is generated from `marketing/app_store/screenshots/export.html` mockup artwork, not captured from the current Flutter app UI. This does not meet the THR-27 acceptance criterion that screenshots are captured from the current app.
- Google Play feature graphic is not present in `marketing/app_store/`.
- Google Play screenshots currently include alpha channels; Play screenshots should be exported as JPEG or 24-bit PNG without alpha.
- Screenshot story order is close, but the first three screenshots are project tracking, project list, and counter/resume. The original PM storyboard expected first-three coverage of project tracking, resume, and pattern context. If we keep the current order, Product/CMO should explicitly approve the counter/resume emphasis over earlier pattern context.
- Handoff originally listed a non-approved My Stitch Addiction bundle ID; corrected here to the approved beta bundle/application ID `com.yarnbarf.app`.

## CMO review - 2026-06-21

Verdict: claims are mostly policy-safe, but the current asset package should not be uploaded yet.

Approved from a listing-claims standpoint:

- Screenshot headlines stay focused on the approved RC surfaces: project tracking, resume/counter state, stash, saved patterns, and beta feedback.
- No visible artwork promises marketplace, broad social feed/community, AI pattern generation, designer payouts, subscriptions, store ranking, discounts, testimonials, Ravelry import/sync, or competitor names.
- The listing copy in `app-store-listing-copy-and-screenshot-headlines.md` remains the recommended metadata source for App Store / Google Play text.

Conversion and clarity notes:

- The first screenshot has the strongest value proposition: "Never lose your place again" with project progress, row count, stash, and saved patterns visible.
- The current first-three sequence emphasizes project tracking, project list, and counter/resume. That is acceptable for acquisition clarity if Product approves the order, but it delays explicit pattern-context proof until screenshot 5.
- Screenshot 6 is beta-safe only if positioned as feedback/research. "Vote on what's next" is stronger than the implemented beta feedback script and should be softened before public store upload unless a real voting surface ships.

Upload blockers / follow-ups:

- The final screenshots appear to be polished mockup artwork from `marketing/app_store/screenshots/export.html`, not live captures of the current Flutter app UI.
- Google Play screenshots and icon exports report alpha channels; re-export store-upload files as opaque PNG-24 or JPEG if targeting Play Console upload.
- Google Play feature graphic is missing from the handoff package.
- THR-47 restored the live Android/iOS packaging settings to the approved beta ID `com.yarnbarf.app`; no Jason approval for a different release bundle/application ID is attached.

## Team follow-up

- Product/CMO: Review screenshot order and copy for listing conversion and policy-safe claims.
- Designer: Review final icon and screenshot visual consistency now that Jason supplied completed artwork.
- CTO: Include these installed icons in the next build verification and capture any launcher/icon rendering issues.
- Community/Growth: Use beta testers to sanity-check whether the screenshots communicate the app clearly and truthfully.
