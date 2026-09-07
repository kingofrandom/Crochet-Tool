# My Stitch Addiction Beta Test Missions

Use this file to give beta testers focused, repeatable missions instead of asking them to “just test the app.” Each mission should take 10–20 minutes and should be paired with the feedback form in `BETA_FEEDBACK_FORM.md`.

## How to run a beta cycle

1. Pick one primary mission and one optional stretch mission.
2. Send testers the mission, current TestFlight build number, feedback form link, and deadline.
3. Ask each tester to submit the form once per mission, even if everything worked.
4. Triage responses with `BETA_REPORT_TEMPLATE.md`.
5. Fix only the highest-confidence blockers/major issues for the next build.

## Tester instructions to include every week

Copy/paste this into the tester message:

```text
Thank you for helping test My Stitch Addiction!

This week’s mission: <MISSION NAME>
Build: <TESTFLIGHT BUILD NUMBER>
Deadline: <DATE/TIME>
Feedback form: <FORM LINK>

Please submit the form even if nothing breaks. The most useful feedback is:
1. What you tried to do.
2. What happened.
3. What you expected.
4. A screenshot or screen recording if something looked wrong.
```

## Mission 1 — Fresh install and first project

**Goal:** Confirm a new beta tester can understand the app and create their first project.

**Estimated time:** 10–15 minutes

### Steps

1. Install or update to the latest TestFlight build.
2. Open the app from a fresh state.
3. Complete the beta welcome or onboarding screen.
4. Create a new project named after a real or fake work-in-progress.
5. Add at least one project detail such as yarn, hook size, notes, or pattern context.
6. Open the project detail screen.
7. Find the next action to resume/start making.
8. Submit feedback about anything that felt unclear.

### Pass criteria

- Tester can create a project without help.
- Tester understands where the project lives after saving.
- Tester can identify how to resume/start work from the project detail screen.
- No raw developer/configuration errors are shown to the tester.

### Watch for

- Confusion between “project,” “pattern,” and “making mode.”
- Empty states that do not explain what to do next.
- Buttons hidden below the fold or obscured by keyboard/sheets.
- Login/demo/beta state confusion.

## Mission 2 — Making mode / row counter resume loop

**Goal:** Confirm the core maker workflow works: start, increment, note, close, reopen, resume.

**Estimated time:** 10–20 minutes

### Steps

1. Open an existing project or create a new one.
2. Start/resume making mode.
3. Increment the row/round counter at least three times.
4. Add one note such as “changed colors” or “fixed stitch count.”
5. Leave the project screen.
6. Fully close and reopen the app.
7. Return to the same project.
8. Confirm the latest counter value and note are still visible.

### Pass criteria

- Counter changes are understandable and persist after app restart.
- Latest note is easy to find.
- Project detail screen makes resume/start action obvious.
- Tester can recover their place without remembering app-specific steps.

### Watch for

- Counter resets or wrong row/round values.
- Resume action below the fold.
- Lost notes.
- Confusing labels around row vs round.

## Mission 3 — Pattern and project clarity

**Goal:** Learn whether testers understand how pattern information relates to an active project.

**Estimated time:** 10–15 minutes

### Steps

1. Create or open a project.
2. Add or reference pattern information if the current build supports it.
3. Navigate between project detail, pattern/library screens, and making mode.
4. Explain in the feedback form what you think “project” and “pattern” mean in this app.

### Pass criteria

- Tester can explain the difference in their own words.
- Navigation labels do not create circular/confusing paths.
- Any missing pattern features are messaged as not-yet-available, not broken.

### Watch for

- Testers expecting a pattern import where none exists yet.
- Testers losing their way between project and pattern screens.
- Feature ideas that are valid but not beta blockers.

## Mission 4 — Accessibility and large text

**Goal:** Catch Dynamic Type, large text, and layout issues before broader beta.

**Estimated time:** 10–15 minutes

### Steps

1. On iPhone, go to Settings → Accessibility → Display & Text Size.
2. Increase text size. If comfortable, also turn on Bold Text.
3. Reopen My Stitch Addiction.
4. Complete Mission 1 or Mission 2 with large text enabled.
5. Screenshot anything clipped, overlapping, hidden, or impossible to tap.

### Pass criteria

- Bottom sheets and menus remain scrollable.
- Primary actions are visible and tappable.
- Text does not overlap controls.
- No screen traps the user with no visible close/save/cancel action.

### Watch for

- Bottom sheets that clip buttons.
- Tab labels or cards that overflow.
- Primary action hidden behind system UI or keyboard.
- Hard-coded heights that fail with larger text.

## Mission 5 — Real project test

**Goal:** Observe how the app behaves with a real maker using real language and expectations.

**Estimated time:** 20–30 minutes

### Steps

1. Pick an actual crochet/knitting project.
2. Add it to the app with real details.
3. Use the app while making for at least 15 minutes.
4. Add notes and counter updates as naturally as possible.
5. Submit feedback about what helped, what slowed you down, and what you ignored.

### Pass criteria

- Tester sees a reason to come back to the app.
- Core workflow does not require explanation from Jason/team.
- The app supports the tester’s real-world making session without getting in the way.

### Watch for

- “I forgot to use it” moments.
- Places where paper notes still felt easier.
- Requests that indicate missing core value vs future nice-to-have.

## Mission 6 — Edge cases and recovery

**Goal:** Find frustrating edge cases while keeping the scope beta-focused.

**Estimated time:** 10–20 minutes

### Steps

1. Try a very long project name.
2. Try a very long note.
3. Background the app mid-flow and reopen it.
4. If safe, briefly toggle airplane mode and reopen the app.
5. Try to recover from any confusing state without force-quitting.

### Pass criteria

- Long content does not break layout.
- App state recovers gracefully after background/reopen.
- Offline or configuration limitations are explained in human language.

### Watch for

- Raw backend/Supabase/PowerSync errors.
- Buttons pushed offscreen.
- App crashes or white screens.
- Duplicate projects/notes/counter updates.

## Suggested four-week beta cadence

| Week | Primary mission | Optional mission | Main decision |
| --- | --- | --- | --- |
| 1 | Fresh install and first project | Accessibility and large text | Can a new tester start without help? |
| 2 | Making mode / row counter resume loop | Edge cases and recovery | Is the core maker loop reliable? |
| 3 | Real project test | Pattern and project clarity | Does the app create real beta value? |
| 4 | Re-test fixed blockers | Accessibility and large text | Is this build ready for broader testers? |

## Completion target

For each mission, aim for:

- 5+ tester responses before drawing conclusions.
- 0 unresolved blockers.
- No more than 2 unresolved major issues.
- Clear next-build scope limited to the highest-impact fixes.
