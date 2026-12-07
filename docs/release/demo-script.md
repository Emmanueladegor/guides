# Three-minute submission recording

Record real on-screen behavior with synthetic learner data. Use the configured personal API key privately. Never show credentials, client data, development mailbox tokens or private contact information. Keep the complete video within three minutes.

## 0:00 to 0:25: Starting point

Show the confirmed profile: current skills, proficiency, experience and goal. Briefly show an AI discovery result and correct a removable skill chip. Explain that confirmed skills and inferred suggestions remain distinct.

## 0:25 to 0:55: Explain the gaps

Show a role or project goal and its AI proposal. On the comparison, point to a starter graph skill ID, current level, required level and the explanation. Custom entries are labelled. Do not imply that a missing profile entry proves someone lacks the skill.

## 0:55 to 1:25: Turn it into a path

Show ordered steps, approximate practice minutes, study pace and completion criteria. Accept the proposal explicitly. Open the saved AI-generated lesson and show a useful explanation or exercise tied to the goal. Videos are supplementary and can be omitted from the recording.

## 1:25 to 2:00: Show evidence and progress

Save a fictional practice answer, attempt the knowledge check and explicitly mark a step complete. Open Progress and reload. Show Done, the next focused session and the portable report. Clarify that completion is self-reported and quiz grading is separate.

## 2:00 to 2:25: Change the path

Use a prepared QA path with one completed step. Edit its completion criterion, review the draft, then accept. Show that changed criteria need fresh completion while earlier work stays in history. Do not skip the acceptance action.

## 2:25 to 2:50: Show failure recovery

Record a controlled failure on a separate QA environment with an intentionally invalid or missing test credential, never by changing the live learner environment. Label this clearly as a failure test. Show the configuration/authentication message and retained answer, then show recovery with the valid configuration or previously saved learning. Do not present a fake provider response as live AI output.

## 2:50 to 3:00: Engineering evidence

Show the repository's stack description and one short decision-log entry explaining a tested correction, such as provider exception recovery. State that core learning, persistence and AI orchestration run in Elixir/Phoenix, with Oban for durable jobs.

## Before recording

- Complete the end-to-end guide in `docs/qa/2026-12-07-end-to-end.md`.
- Prepare the QA revision and failure scenes without touching the learner account.
- Sanitize exported agent logs: remove secrets, local machine paths, personal emails and account IDs. Keep genuine configuration and Git history.
- Check the current official submission form and deadline. The organizer's relaxed work-log cap is recorded as participant-supplied clarification, not independently verified Slack access.
