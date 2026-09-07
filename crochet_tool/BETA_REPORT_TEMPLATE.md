# Beta Cycle Report Template

Use this template after each weekly mission. The goal is to turn raw beta feedback into a short next-build decision, not to capture every possible idea.

Copy this file into a dated report when a cycle closes, for example:

```text
beta-reports/2026-06-24-build-42-mission-1.md
```

---

# My Stitch Addiction Beta Report — <DATE>

## Cycle summary

| Field | Value |
| --- | --- |
| TestFlight build | <BUILD NUMBER> |
| Primary mission | <MISSION NAME> |
| Optional mission | <MISSION NAME OR NONE> |
| Feedback window | <DATES> |
| Total responses | <NUMBER> |
| Completed mission | <NUMBER> |
| Blocked testers | <NUMBER> |
| Devices represented | <DEVICE LIST> |

## Decision

Choose one:

- [ ] Ready for broader beta
- [ ] Needs one focused fix build
- [ ] Needs multiple blocker fixes before broader beta
- [ ] Pause beta and re-scope core flow

### Recommended next build scope

1. <Fix or improvement>
2. <Fix or improvement>
3. <Fix or improvement>

Keep this list short. Anything outside the top three should usually move to backlog unless it is a true blocker.

## Blockers

| Issue | Evidence | Affected testers | Owner | Status | Issue link |
| --- | --- | --- | --- | --- | --- |
| <Title> | <Quote/screenshot summary> | <N> | <Owner> | New/Accepted/Fixed | <URL> |

## Major issues

| Issue | Evidence | Affected testers | Owner | Status | Issue link |
| --- | --- | --- | --- | --- | --- |
| <Title> | <Quote/screenshot summary> | <N> | <Owner> | New/Accepted/Fixed | <URL> |

## Minor issues / polish

| Issue | Evidence | Status |
| --- | --- | --- |
| <Title> | <Quote/screenshot summary> | Backlog/Fixed/Won’t fix now |

## Feature ideas

Capture ideas without letting them hijack beta readiness.

| Idea | Source/evidence | Decision |
| --- | --- | --- |
| <Idea> | <Tester quote/count> | Backlog/Research/Reject for MVP |

## Positive signals

List things that worked or testers liked. These are useful for confidence and launch messaging.

- <Positive signal>
- <Positive signal>
- <Positive signal>

## Product/UX observations

Summarize what testers appeared to misunderstand or value.

- <Observation>
- <Observation>
- <Observation>

## Screenshots/videos reviewed

| Asset | What it shows | Action |
| --- | --- | --- |
| <Link/path> | <Summary> | <Fix/backlog/no action> |

## Automated checks for next build

Before releasing the next TestFlight build, run:

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze --no-fatal-infos
flutter test
```

Add/confirm targeted coverage for accepted issues:

- [ ] Widget/unit test added for each fixed bug when practical.
- [ ] Large-text regression tested if layout/accessibility was involved.
- [ ] Reopen/resume persistence tested if counter/note/project state was involved.
- [ ] Raw backend/config errors are hidden behind human-friendly beta messaging.

## Team assignments

| Role | Assignment |
| --- | --- |
| ProductLead | <Mission interpretation / scope decision> |
| UXDesigner | <Screenshots/layout/copy issues> |
| CTO | <Fixes/tests/build gate> |
| GrowthLead | <Tester follow-up/reminders> |
| CEO | <Final next-build priority call> |

## Tester follow-up message

```text
Thank you for testing My Stitch Addiction this week.

What we learned:
- <Top learning>
- <Top learning>

What we’re fixing next:
- <Fix 1>
- <Fix 2>

What worked well:
- <Positive signal>

We’ll send the next TestFlight mission when the next build is ready.
```
