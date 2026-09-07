# Beta Feedback Form Setup

Create one reusable feedback form for all My Stitch Addiction beta missions. Use the same form every week so responses collect in one place and can be summarized into `BETA_REPORT_TEMPLATE.md`.

## Live form

- Tester response link: https://docs.google.com/forms/d/e/1FAIpQLScZx7JfUo9kNEDSxbOLL91S3O53Qx8bxkMuBir9NUmA71bx3A/viewform
- Editor link: https://docs.google.com/forms/d/1oEsPK3vPuVi3SWkxjvmz5BBi-2V8cRGFPu019XWe6nE/edit
- Form ID: `1oEsPK3vPuVi3SWkxjvmz5BBi-2V8cRGFPu019XWe6nE`

## Recommended tool

Start with Google Forms → Google Sheets because it is fast, familiar, and easy to share with non-technical testers. Airtable, Notion, GitHub Issues, or Linear can replace this later if the beta process outgrows a simple form.

## Form title

```text
My Stitch Addiction Beta Feedback
```

## Form description

```text
Thank you for testing My Stitch Addiction. Please submit one response for each beta mission you try, even if everything worked. Screenshots and specific steps are extremely helpful.
```

## Form fields

### 1. Tester name

- Type: Short answer
- Required: Yes

### 2. Email or preferred contact

- Type: Short answer
- Required: Optional

### 3. TestFlight build number

- Type: Short answer
- Required: Yes
- Help text: “You can find this in TestFlight or in the beta message you received.”

### 4. Device model

- Type: Short answer
- Required: Yes
- Examples: “iPhone 15,” “iPhone SE,” “iPad mini”

### 5. iOS version

- Type: Short answer
- Required: Yes
- Example: “iOS 18.5”

### 6. Mission tested

- Type: Multiple choice
- Required: Yes
- Choices:
  - Mission 1 — Fresh install and first project
  - Mission 2 — Making mode / row counter resume loop
  - Mission 3 — Pattern and project clarity
  - Mission 4 — Accessibility and large text
  - Mission 5 — Real project test
  - Mission 6 — Edge cases and recovery
  - Other / general feedback

### 7. Were you able to complete the mission?

- Type: Multiple choice
- Required: Yes
- Choices:
  - Yes, completed without issues
  - Yes, but something was confusing/frustrating
  - No, I got blocked
  - I did not finish for unrelated reasons

### 8. What happened?

- Type: Paragraph
- Required: Yes
- Prompt: “Tell us what you tried, what happened, and what you expected.”

### 9. Severity

- Type: Multiple choice
- Required: Yes
- Choices:
  - Blocker — I could not continue
  - Major — I could continue, but it was frustrating
  - Minor — polish, wording, or small layout issue
  - Idea — feature request or suggestion
  - Positive — something worked well

### 10. Screenshot or screen recording

- Type: File upload
- Required: Optional
- Accepted types: Images and videos
- Note: If Google Forms file upload is inconvenient for external testers, use a separate shared Drive folder and ask testers to paste a link in the next field.

### 11. Screenshot/video link

- Type: Short answer
- Required: Optional

### 12. Accessibility settings used

- Type: Checkboxes
- Required: Optional
- Choices:
  - Default text size
  - Larger text enabled
  - Bold text enabled
  - Reduce motion enabled
  - VoiceOver enabled
  - Not sure

### 13. What was confusing?

- Type: Paragraph
- Required: Optional

### 14. What worked well?

- Type: Paragraph
- Required: Optional

### 15. Would you use this again for a real project?

- Type: Linear scale 1–5
- Required: Optional
- Labels:
  - 1 = No
  - 5 = Yes, definitely

## Response sheet columns to add manually

After linking the form to a Google Sheet, add these triage columns to the right of the form response columns:

| Column | Purpose |
| --- | --- |
| Triage status | New, Needs info, Accepted, Duplicate, Fixed, Won’t fix now |
| Owner | Product, UX, CTO, Growth, Jason |
| Issue link | GitHub/Paperclip/Linear issue URL |
| Duplicate of | Link or short description |
| Next build? | Yes/No |
| Notes | Triage notes |

## Severity definitions for triage

- **Blocker:** Tester cannot complete the mission or app appears broken.
- **Major:** Tester can continue but confidence or usability is meaningfully hurt.
- **Minor:** Cosmetic, copy, spacing, or small issue that does not block the mission.
- **Idea:** Feature request; do not treat as beta blocker unless multiple testers identify it as required for core value.
- **Positive:** Keep these. They are useful for launch copy and product confidence.

## Duplicate grouping rules

Group responses as duplicates when they share the same root problem, not just the same screen.

Examples:

- Same issue: “Save button hidden at large text” and “Cannot tap save on bottom sheet with large text.”
- Different issue: “Save button hidden at large text” and “Save button wording is confusing.”

## Optional Google Apps Script automation

If you want lightweight automation later, add a script that:

1. Emails/Telegram-notifies Jason when severity = Blocker.
2. Posts a daily summary during active beta weeks.
3. Creates a draft GitHub issue for accepted blockers/major issues.

Do not add this until the basic form is collecting useful data.

## Weekly tester reminder copy

### Launch message

```text
New My Stitch Addiction beta mission is ready!

Mission: <MISSION NAME>
Build: <BUILD NUMBER>
Deadline: <DATE>
Feedback form: <FORM LINK>

Please submit the form once when you finish, even if everything worked. Screenshots are especially helpful for anything confusing or broken.
```

### 48-hour reminder

```text
Quick reminder: if you have 10–15 minutes, please complete this week’s My Stitch Addiction beta mission by <DATE>.

Mission: <MISSION NAME>
Feedback form: <FORM LINK>

“No issues” responses are useful too — they help us know what is safe for the next build.
```

### Thank-you / report teaser

```text
Thank you for testing this week. We’re reviewing the feedback now and will roll the highest-priority fixes into the next TestFlight build.
```
