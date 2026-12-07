# Hackathon quality gates

The five challenge capabilities are the release contract. More features or animation cannot substitute for them. Use synthetic learner data only. Keep AI_PROVIDER disabled during offline validation; fake-provider results are test fixtures, never evidence of live AI.

## Evidence recorded on 6 December 2026

`mix precommit`: 176 tests passed. `node --test assets/test/*.test.mjs`: 9 passed.
These are automated results, not a claim of complete browser, security or accessibility certification.

| Capability | Existing automated evidence | Final demo gate |
| --- | --- | --- |
| Skill profile | Persistence, explicit proficiency, correction, scoped custom skills | Save skills/levels/experience/goal and reload |
| Gap analysis | Graph identities, scoped requirements, profile changes recompute gaps | Explain and edit missing skills |
| Learning path | Draft acceptance, estimates, prerequisite validation | Show ordered steps and effort |
| Progress | Explicit completion, reload, revision retention and changed criteria | Complete a step, show next step, revise without hiding history |
| Agent feature | Invalid output, bounded retries, durable requests, manual fallback | PENDING: real LLM doing useful work and a visible failed-call recovery |

## Standards-informed manual acceptance — pending full audit

Reference [WCAG 2.2 AA](https://www.w3.org/WAI/WCAG22/quickref/) for keyboard operation, visible/unobscured focus, labels, errors, contrast, target size and reflow. Check light/dark themes, 200% text zoom, 320 CSS-pixel reflow, keyboard-only auth-to-progress journey, and OS reduced motion. Record actual viewport sizes and results, not requested sizes alone. Preserve soft fields while keeping keyboard focus visible.

Reference [OWASP ASVS 5.0](https://asvs.owasp.org/) for authentication, authorization, input/output validation and session protection. Existing scope and validation tests are partial evidence only. Check cross-account direct URLs/events, expired sessions, logout, escaped untrusted content, and secret-free logs before release. Do not claim ASVS compliance without a complete mapped assessment.

Exercise desktop and mobile sidebar, back/forward, refresh, reconnect, invalid input, empty states, double submits and stale edits. No silent lost drafts, fake grading, invented videos, or success before persistence. Measure performance on the hosted build; local tests do not establish production performance.

## Demo rehearsal (maximum 3 minutes)

- 0:00–0:30: current skills, experience and goal.
- 0:30–1:00: grounded gap analysis and a correction.
- 1:00–1:35: roadmap, estimates and next lesson.
- 1:35–2:10: classroom exercise, completion and persisted progress.
- 2:10–2:50: useful real agent output and controlled failure fallback.
- 2:50–3:00: show next action; finish.

Rehearse offline now with clearly labelled sample data. Reserve final recording until live integration is verified. Later live testing uses a small fixed request set and records usage; do not repeatedly regenerate for visual changes.

Submission gate: public repo; Elixir/Phoenix stack named; reproducible README; clear decision log (organizer relaxed the line cap, per participant clarification on December 7); sanitized agent files/logs; unchanged git history; screen recording under 3 minutes. Deadline: 9 December 2026 at 09:00 CET (09:00 Lagos).
