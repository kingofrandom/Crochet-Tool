# My Stitch Addiction Beta RC Checklist

This checklist is the lightweight gate for releasing a TestFlight build to beta testers. It connects the technical Flutter gate with the human beta mission loop.

## Related beta docs

- `BETA_TEST_MISSIONS.md` — weekly tester missions.
- `BETA_FEEDBACK_FORM.md` — Google Form/Sheet setup and reminder copy.
- `BETA_REPORT_TEMPLATE.md` — weekly triage/report format.
- `.github/ISSUE_TEMPLATE/beta-feedback.yml` — actionable beta feedback issue template.
- `TESTING_GUIDE.md` — local web/simulator/device testing instructions.

## Release candidate identity

- [ ] App name shown to users: My Stitch Addiction.
- [ ] iOS bundle ID: `com.yarnbarf.app`.
- [ ] App icon and launch assets are present.
- [ ] TestFlight build number is known and included in tester messages.
- [ ] Privacy/permission strings are human-readable and do not expose raw implementation details.

## Pre-build source gate

Run from `crochet_tool/`:

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze --no-fatal-infos
flutter test
```

Record the output summary in the build notes or beta report.

## Beta-critical automated coverage

Before broadening the beta group, maintain coverage for these areas:

- [ ] App identity / bundle configuration.
- [ ] Beta welcome / first-run UX.
- [ ] Beta feedback or QA screen does not expose raw config errors.
- [ ] Main tab navigation accessibility.
- [ ] Project detail resume checklist.
- [ ] Add project sheet large text / scrollability.
- [ ] Counter behavior.
- [ ] Demo seed data if demo mode is used for testers.
- [ ] Subscription readiness messaging, if visible in the build.

Current test files already found in the repo include:

- `test/platform/app_identity_test.dart`
- `test/presentation/beta_qa_screen_test.dart`
- `test/presentation/beta_feedback_screen_test.dart`
- `test/presentation/main_tab_navigator_accessibility_test.dart`
- `test/presentation/project_detail_resume_checklist_test.dart`
- `test/presentation/add_project_sheet_test.dart`
- `test/presentation/widgets/counter_widget_test.dart`
- `test/core/demo/demo_seed_data_test.dart`
- `test/presentation/subscription_readiness_screen_test.dart`

## Manual smoke test before TestFlight upload

Complete this on simulator or physical device:

- [ ] Launch app.
- [ ] Confirm beta welcome/onboarding is understandable.
- [ ] Create a project.
- [ ] Open project detail.
- [ ] Start/resume making mode or equivalent current flow.
- [ ] Increment row/round counter.
- [ ] Add a note.
- [ ] Close and reopen app.
- [ ] Confirm project/counter/note state is still understandable.
- [ ] Enable larger text and repeat the highest-risk bottom sheet/menu flow.
- [ ] Confirm no raw Supabase/PowerSync/backend/config errors are shown to testers.

## TestFlight release notes template

```text
My Stitch Addiction beta build <BUILD NUMBER>

This build is focused on:
- <Primary focus>
- <Fix/improvement>
- <Fix/improvement>

This week’s beta mission:
<MISSION NAME>

Please submit feedback here:
<FORM LINK>
```

## Human beta launch checklist

- [ ] Pick the mission from `BETA_TEST_MISSIONS.md`.
- [ ] Confirm the feedback form link is live.
- [ ] Confirm the response sheet has triage columns from `BETA_FEEDBACK_FORM.md`.
- [ ] Send launch message to testers.
- [ ] Schedule or send 48-hour reminder.
- [ ] Close the cycle with `BETA_REPORT_TEMPLATE.md`.
- [ ] Create issues for accepted blockers/major issues using `.github/ISSUE_TEMPLATE/beta-feedback.yml`.

## Beta exit criteria for a given build

A build is ready for broader beta only when:

- [ ] 5+ testers complete the primary mission or Jason explicitly approves a smaller sample.
- [ ] 0 unresolved blockers remain.
- [ ] No more than 2 unresolved major issues remain.
- [ ] Accessibility/large text issues do not block primary flows.
- [ ] The next-build scope is limited to the top fixes from the beta report.
- [ ] Testers can explain the core value of the app in their own words.

## Known local build pitfall

The repo lives under OneDrive/CloudStorage. If iOS build/codesign fails with resource fork, Finder metadata, or other CloudStorage-related errors, do not treat it as an app source failure. Verify packaging from a temporary local copy outside OneDrive as documented in the project skill and existing build handoff notes.
