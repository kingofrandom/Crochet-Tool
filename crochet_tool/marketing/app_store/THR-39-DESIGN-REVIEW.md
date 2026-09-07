# THR-39 Final Artwork Design Review

Date: 2026-06-21
Reviewer: Designer
Scope: live `marketing/app_store` artwork and installed launcher icon assets.

## Verdict

Design review passed for visual consistency and store screenshot readiness, with one pre-upload follow-up outside the visual system:

1. Store/icon PNGs include an alpha channel and should be re-exported as opaque PNGs before App Store / Play Console upload.
2. Bundle/application ID follow-up resolved by THR-50: the live app and active store handoff now preserve the approved beta ID `com.yarnbarf.app`.

## Reviewed

- `marketing/app_store/icon/icon-1024.png`
- `marketing/app_store/icon/android/icon-512.png`
- `marketing/app_store/icon/ios/*`
- `marketing/app_store/icon/android/*`
- `marketing/app_store/screenshots/ios_6_9/01-promise.png` through `06-makers.png`
- `marketing/app_store/screenshots/google_play/01-promise.png` through `06-makers.png`
- `marketing/app_store/source/creative-board.html`
- `marketing/app_store/screenshots/export.html`
- Installed iOS launcher icon assets under `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
- Installed Android launcher icon assets under `android/app/src/main/res/mipmap-*`

## Findings

- Icon direction is consistent with My Stitch Addiction: warm, fiber-specific, textless, and recognizable as yarn/craft rather than generic wellness.
- App Store and Google Play screenshot systems use the same palette, type, headline structure, device framing, and feature order.
- Screenshot claims stay within current RC-safe product surfaces: projects, row/round counter, yarn stash, pattern library, and beta feedback.
- No marketplace, broad social feed, AI pattern-generation, subscription, or designer-payout claim appears in active screenshot exports.
- Active `marketing/app_store` folders no longer contain old concept artifacts or a `concepts/` folder.
- Export dimensions match expected targets:
  - iOS screenshots: 1290 x 2796
  - Google Play screenshots: 1080 x 1920
  - iOS marketing icon: 1024 x 1024
  - Android marketing icon: 512 x 512
- Sampled installed launcher icons match the marketing masters byte-for-byte:
  - iOS 1024 master to AppIcon 1024
  - iOS 120 source to AppIcon 60@2x
  - Android 192 source to xxxhdpi launcher
  - Android 48 source to mdpi launcher

## Pre-Upload Follow-Ups

- Re-export `marketing/app_store/icon/icon-1024.png`, `marketing/app_store/icon/android/icon-512.png`, and installed launcher icon PNGs as opaque PNGs if store validation rejects alpha. `sips -g hasAlpha` reports alpha on at least the 1024 and 512 store icons.
- Bundle/application ID reconciliation is complete: use `com.yarnbarf.app` for App Store / Play Console upload unless Jason explicitly approves a future change.
