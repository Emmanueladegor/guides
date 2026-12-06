# Non-LLM delivery status

## Implemented and locally verified

- Account signup, local email confirmation/login, logout and protected routes.
- Skill graph search, manual skill levels/experience, custom skills and profile confirmation.
- Role/project/stack goals, editable gap requirements, manual path generation and explicit acceptance.
- Ordered roadmap with effort estimates, saved study pace, last unfinished lesson resume.
- Classroom practice briefs, saved exercises/questions, draft retention during lesson navigation, history filters and exercise restoration.
- Explicit self-reported completion/reopening, next step and preserved evidence.
- Manual roadmap effort/criteria revision, explicit review/acceptance, stale-tab rejection; unchanged criteria preserve completion and changed criteria retain history but require fresh completion.
- Authored sample explanations, code and fixed-answer quizzes, clearly labelled as sample content.
- Desktop/mobile left sidebar, display modes, reduced motion, GSAP/Lenis lifecycle.

## Ready for configuration, not claimed live

Phoenix release scripts and migration helper are included. Production email uses the existing Swoosh Resend adapter and an environment-configured verified sender. No provider account has been provisioned, no real mail sent, no hosted service deployed. Use deployment.md when host/database/mail credentials are available. Local development continues to use the captured mailbox.

## Intentionally deferred to the LLM phase

- Natural-language skill interpretation and ambiguity handling through a real provider.
- Goal suggestions, semantic gap reasoning and personalized path generation.
- On-demand explanations, code examples, exercises, quizzes and contextual tutoring/review.
- Agent-proposed path adaptations with the existing review/acceptance safeguards.
- Relevant, verified YouTube discovery in generated lessons; no fabricated videos.
- Live timeout/refusal/rate-limit/invalid-output rehearsal, cost/latency evaluation.

The DisabledProvider stays the default and never calls a model. API credentials alone do not enable it. No generated content or AI mastery claims are simulated in the UI. A final demo and submission must wait until all five capabilities—including a real LLM feature—work on screen.

## Remaining delivery verification

Real email, deployment, production database TLS/network setup, real-device keyboard/touch, provider calls, screen-only demo and submission are not locally verified by these milestones. They are explicitly separate from completed offline functionality.
