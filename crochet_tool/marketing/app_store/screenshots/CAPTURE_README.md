# Current Flutter Screenshot Capture

Date: 2026-06-21
App identity: My Stitch Addiction
Bundle/application ID: `com.yarnbarf.app`

## Source

These screenshots are captured from the current Flutter app, not from the older
`marketing/app_store/screenshots/export.html` mockup artwork.

Capture entrypoint:

```text
lib/app_store_screenshot_main.dart
```

The entrypoint uses Riverpod provider overrides and fictional demo data only.
It does not expose private tester data or copyrighted pattern body text.

## Commands Run

```bash
npx -y playwright install chromium
./scripts/capture_store_screenshots.sh
./scripts/verify_store_screenshots.sh
```

The capture command builds Flutter web from the screenshot entrypoint, serves
`build/web` locally, and captures each scene with Playwright Chromium.

## Active Upload Folders

```text
marketing/app_store/screenshots/ios_6_9/
marketing/app_store/screenshots/google_play/
```

Counts and sizes:

- iOS 6.9: six PNG screenshots at `1290 x 2796`
- Google Play phone: six JPG screenshots at `1080 x 1920`

Final upload order:

1. `01-projects-home` - project tracking
2. `02-project-detail` - resume work and progress context
3. `03-pattern-detail-making` - pattern notes and making context
4. `04-stash-list` - yarn stash organization
5. `05-beta-welcome` - app identity and first-run workspace
6. `06-beta-feedback` - beta feedback/research posture

Traceable generated copies are also kept under:

```text
marketing/app_store/ios/iphone_6_9/
marketing/app_store/google_play/phone/
```

## Verification Notes

`./scripts/verify_store_screenshots.sh` passed for all active and traceable
outputs.

Representative visual review found current Flutter UI, fictional demo content,
and no debug banner. The capture set avoids marketplace, social network, AI
pattern generation, subscription, and payout promises.

Flutter web build warnings observed during capture:

- Several iOS/macOS plugins do not yet support Swift Package Manager.
- The web wasm dry run reports `speech_to_text` uses `dart:html`/`dart:js_util`.

Those warnings did not block screenshot export.

Launcher icon render finding: no new launcher icon issue was introduced or
tested in this screenshot task. Existing icon render follow-up remains tied to
the next simulator/device build verification.
