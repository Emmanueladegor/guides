# Visible skill comparison and progress evidence

**Goal:** Make the five hackathon capabilities understandable in one continuous journey, and add useful session planning and a portable progress summary.
**Architecture:** Existing Elixir contexts remain authoritative. Gap comparisons appear only for the goal associated with the displayed path. Session estimates and progress reports use persisted data and never trigger model calls. JavaScript only copies report text to the clipboard with an honest fallback.
**Tech stack:** Phoenix LiveView, Ecto, existing GSAP hooks.

User authorized implementation and recommended extensions. Preserve the current design, learner account, existing evidence and shared AI budget. No new service integration.

- [x] Test then implement path-scoped comparison retrieval, including mismatched goals and account isolation.
- [x] Render accessible current/required/status comparisons, with starter graph versus custom provenance, on gaps and matching roadmap.
- [x] Test then implement a focused-session estimate and a scoped plain-text progress report. Distinguish self-report, practice and quiz attempts; do not export raw answers or account identifiers.
- [x] Add progress route, next-session criteria and copyable report, including clipboard failure feedback. Correct source labels.
- [x] Run failure/revision regressions, full precommit, JS tests, asset build and QA browser checks. Update worklog, README and practical testing instructions; commit and push.

Acceptance: unknown proficiency is not counted as mastery; comparison cannot appear for another goal or account; report follows the accepted version and preserves historical completion counts; copying does not claim success on failure; no automatic completion, timer or additional AI call.
