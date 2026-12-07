# Gu!des Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans or, if the user chooses delegation, superpowers:subagent-driven-development to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Deliver a working conversational learning workspace covering all five hackathon capabilities before 9 December 2026, 09:00 Lagos/CET.

**Architecture:** One Phoenix application owns authentication, learning state, agent orchestration and LiveView screens. PostgreSQL stores durable records and Oban jobs; LiveView subscribes to account-scoped updates. JavaScript hooks own animation and browser drafts, while all core service logic remains Elixir.

**Tech Stack:** Approved: Elixir, Phoenix, LiveView. Proposed supporting choices: PostgreSQL/Ecto, Oban, Req, Phoenix-generated authentication, Tailwind, GSAP and Lenis. One LLM provider adapter and YouTube Data API enrichment.

**Spec:** [Complete product plan](../../product/product-plan.md). This implementation plan resolves stack and recommends implementation defaults; provider accounts, model access and hosting availability must be verified during Task 1.

## Global constraints

- All developer experience levels; role, project and stack goals.
- Five core capabilities must work visibly: profile, gap analysis, timed path, progress check, real LLM feature.
- Free-text skills, synonyms and custom skills; the supplied taxonomy is not a prerequisite graph.
- Important interpretations and consequential path changes require user confirmation.
- Preserve account isolation and evidence provenance; model output is untrusted data.
- One active path per account; on-demand lessons; no arbitrary code execution.
- Keep original starter files; sources outside this repository remain read-only.
- Solo entry using coding agents. Record real decisions before/with implementation; the organizer relaxed the line cap per participant clarification on December 7, use Decision: Dn commit trailers, preserve history.
- Deadline: 9 December 2026 at 09:00 CET / 09:00 Lagos. Target submission: 8 December evening.
- Recommendations below are implementation defaults, not claims that services are already configured.

## Review focus

1. Ambiguous or unfamiliar skill names: retain original wording, ask for clarification, permit custom entries (Task 3).
2. Duplicate requests and browser disconnects during generation: one saved result and recoverable status (Task 2).
3. Stale revisions or changed completion criteria: no lost evidence or automatic completion transfer (Task 6).
4. Cross-account URLs, events and PubSub subscriptions: no unauthorized data access (Tasks 1–2 and 7).
5. Invalid model content, missing video and expired sessions: honest recovery without fabricated content or progress (Tasks 2, 5 and 7).

## 1. Architecture and boundaries

```mermaid
flowchart LR
  Browser[LiveView workspace + JS hooks] --> Web[Phoenix routes / authenticated scope]
  Web --> Contexts[Profiles / Conversations / Learning]
  Contexts --> DB[(PostgreSQL)]
  Contexts --> Jobs[Oban generation jobs]
  Jobs --> AI[Validated LLM adapter]
  AI --> Provider[LLM API]
  Jobs --> Media[YouTube metadata lookup]
  Jobs --> DB
  Jobs --> PubSub[Scoped PubSub notification]
  PubSub --> Web
```

Use ordinary contexts, changesets, Ecto.Multi transactions and supervised workers. No separate frontend deployment, vector database, Redis, microservices or autonomous agent framework in this delivery. Taxonomy retrieval begins with database search and aliases; the LLM resolves relevant candidates and may propose custom entries. No long-running GenServer per learner.

LiveViews render and route user actions; contexts enforce ownership and business rules. PubSub sends record IDs/status, and the subscriber reloads through an authorized context. Do not broadcast lesson text or evidence across broad topics. Persist before announcing success.

### File map (paths relative to repository root)

| Files | Responsibility |
|---|---|
| `mix.exs`, `config/runtime.exs`, `lib/guides/application.ex` | Dependencies, secrets/configuration, supervision |
| `lib/guides/accounts.ex`, `lib/guides/accounts/`, `lib/guides_web/user_auth.ex` | Generated users, tokens, scope, authentication |
| `lib/guides/skills.ex`, `lib/guides/skills/` | Supplied taxonomy, aliases, custom skill identity |
| `lib/guides/profiles.ex`, `lib/guides/profiles/` | Profile revisions, experience and skill proficiency |
| `lib/guides/conversations.ex`, `lib/guides/conversations/` | Saved messages and proposal cards |
| `lib/guides/learning.ex`, `lib/guides/learning/` | Goals, gaps, versions, lessons, quizzes, evidence, progress |
| `lib/guides/ai.ex`, `lib/guides/ai/{provider,openai_provider,validator,generate_worker}.ex` | Request lifecycle, provider contract, validation, jobs |
| `priv/prompts/`, `priv/schemas/` | Versioned prompts and structured-output contracts |
| `lib/guides/media/youtube.ex` | Real video lookup and validated metadata |
| `lib/guides_web/live/` | Workspace, profile, roadmap, classroom, progress, settings |
| `lib/guides_web/components/learning_components.ex` | Cards, choices, status and evidence UI |
| `assets/js/hooks/`, `assets/css/app.css` | GSAP/Lenis lifecycle, drafts, responsive UI |
| `priv/repo/migrations/`, `priv/repo/seeds.exs` | Schema and repeatable taxonomy import |
| `test/guides/`, `test/guides_web/live/`, `test/support/` | Context, worker, auth and LiveView tests |

## 2. Authentication and deployment defaults

Recommend Phoenix `mix phx.gen.auth Accounts User users` with LiveView: email confirmation/magic-link login, optional password setup, logout and generated sensitive-action reauthentication. Keep generated security behavior rather than writing bespoke token handling. Use a real transactional email transport for deployed login; verify delivery on December 6. Local mailbox preview is development-only. Do not add GitHub OAuth in the initial delivery unless email delivery is blocked and an OAuth application is available.

Every context receives `%Accounts.Scope{}`. Derive owner IDs from the scope, never a form or model response. Protect both HTTP routes and LiveView mounts/events. On logout invalidate the session and disconnect authenticated sockets. Expired sessions redirect to login with a safe local return path. Draft browser storage uses account-specific keys and clears on logout; no sensitive data in shared unscoped keys.

Deploy a single long-running Phoenix release/container plus managed PostgreSQL on a host supporting WebSockets. Prefer an already accessible account; provision a staging URL on December 6. Resolve host availability before spending time on host-specific automation. Include release migrations, database backups, health endpoint and secrets configuration. Do not depend on a serverless request lifetime for background work. A reproducible local run remains mandatory even with a hosted demo.

## 3. Database and state

Use UUID primary keys for application entities, UTC timestamps, foreign keys and unique constraints. Preserve original taxonomy IDs as unique external IDs. Owned rows carry user_id; verify associated rows belong to the same owner within contexts/transactions.

| Tables | Essential information |
|---|---|
| `users`, `users_tokens` | Generated authentication and sessions |
| `skills`, `skill_aliases` | Original graph ID/name/parent; aliases; custom entries have owner_id |
| `profiles`, `profile_skills` | Experience, study minutes, confirmation/version; original wording, skill_id, proficiency, provenance |
| `conversations`, `messages` | Owner, optional step context, role, text, structured card payload, client request ID |
| `goals`, `goal_requirements` | Role/project/stack, success criteria; editable target skills and gap explanations |
| `paths`, `path_versions`, `path_steps` | Active version pointer; immutable accepted versions; ordered modules/steps, stable step key, outcome, criteria, estimates, dependency keys |
| `lessons`, `quiz_keys`, `video_resources` | Step/content version, validated lesson JSON, server-only answer key, verified video metadata |
| `quiz_attempts`, `evidence`, `reviews`, `completion_events` | Submitted answers/text, deterministic score, AI assessment, honest completion basis |
| `learning_positions` | Last visited active step, unique per user/path |
| `agent_requests`, `oban_jobs` | Operation/context versions, idempotency key, status, attempts, error category, model/prompt version, usage |

Use JSONB for validated lesson blocks and proposal payloads; relational fields for ownership, ordering, status and queries. Never expose quiz_keys through LiveView assigns or rendered HTML before submission. Retain attempts and archived versions.

Path acceptance updates the active pointer in one transaction after comparing expected version. Completion transfers only when stable step identity AND criteria fingerprint match; otherwise retain prior evidence but require new confirmation. Progress is completed steps / current active steps, with remaining minutes summed over incomplete steps. It is not a mastery score.

Separate path status, generation status, review status and learner completion status. Visiting a page changes only learning position/in-progress state, never completion. Proposed quiz default: three single-answer questions; show exact score without claiming a pass threshold. Explicit completion is permitted with self-reported or AI-reviewed provenance and visible unmet criteria.

## 4. LLM and agent experience

Propose one OpenAI API adapter using Req and structured JSON output, configured with `LLM_MODEL` and `OPENAI_API_KEY`. Pick the accessible model through a small real evaluation in Task 2, then record its exact name in the work log. Account access and cost are not assumed. Keep the provider behind a behaviour so another available endpoint can replace it without changing product contexts.

Operations: `discover_skills`, `suggest_goals`, `analyze_gaps`, `generate_path`, `generate_lesson`, `tutor`, `review_evidence`, `revise_path`. The conversational router selects an allowed next operation from saved onboarding state; the model proposes content and a focused question. It cannot issue SQL or alter authentication/completion directly.

Each call receives the relevant confirmed profile, goal, current version and scoped evidence plus a bounded conversation window (latest 12 messages, maximum 20,000 input characters excluding structured context). Retain older messages in storage. Show suggestion chips and editable proposals, not raw JSON. Preserve original input, clarify ambiguity and require confirmation before profile/goal/path activation.

Common contract: `AI.request(scope, operation, context, idempotency_key) -> {:ok, AgentRequest.t()} | {:error, reason}`. Context must be assembled server-side from authorized records. `Provider.generate(operation, context, opts) -> {:ok, map, usage} | {:error, category}`. `Validator.validate(operation, map, context) -> {:ok, validated_map} | {:error, violations}`.

Request states: queued → running → ready/failed; stale results become superseded. Insert request and job transactionally; unique `(user_id, idempotency_key)` prevents duplicate effects. Workers reload current authorized context, call provider, validate, persist and publish a status notification. A page disappearing must not cancel a durable request. Discard or flag output based on obsolete profile/path versions.

Proposed initial bounds: two concurrent generation jobs globally, one active generation per user, 60-second HTTP timeout, two total provider attempts for transient errors with backoff. Do not retry authentication errors or model refusal automatically. Invalid output may receive one correction attempt within the same two-attempt budget. No stacked HTTP-client retries. Maximum submitted evidence 20,000 characters; maximum generated path 30 steps with positive integer minutes and acyclic dependencies. Explain limits and offer smaller goals rather than truncating silently.

Validate schema AND semantics: real owned skill references, unique steps, prerequisite membership/cycles, positive estimates, required lesson sections and quiz answer references. Escape generated markup; no executable HTML. Model refusal, invalid JSON, timeout and rate limit are separate user-safe failures. Log operation/status/duration/usage without raw credentials or evidence. Tests use fake providers; the submission demo includes real calls.

Generate only the selected lesson. Save explanations, examples, exercises, criteria and quiz as one validated lesson version; do not regenerate on revisit. AI review labels code inspection explicitly; fixed-answer scoring uses the saved server key. No inference that a tutor-provided answer proves independent ability.

YouTube: search via Data API with video-only results; retrieve metadata to check availability/embedding and duration. Let the model select only returned video IDs with a relevance explanation. Store title/channel/link/metadata provenance; cap at two optional videos per lesson and cache lookup results. No result, quota failure or unavailable embed leaves a complete lesson usable. Never imply transcript review when only metadata was used.

### Fallback contract

| Situation | Required behavior |
|---|---|
| AI discovery unavailable | Editable basic profile/goal-intent form and taxonomy search; save draft, retry later |
| New roadmap/lesson fails | Failed status and retry; no invented substitute or partially activated output |
| Existing learning during outage | Saved lessons, quiz scoring, progress, evidence drafts and explicit completion work |
| Review/tutor fails | Retain submitted material; show failure, never fabricate assessment |
| Browser disconnects | Reconnect and load saved request status; clearly distinguish unsent draft from saved message |
| Stale revision | Preserve accepted path; regenerate against current version |
| Video fails | Omit enrichment or offer verified external link; learning proceeds |

## 5. Screens and routes

| Route | Deliverable |
|---|---|
| Generated `/users/...` routes | Registration, login, confirmation, settings/logout |
| `/workspace` and `/workspace/:conversation_id` | Slack-like sidebar, chat/composer, suggestions and artifact panel |
| `/profile` | Confirmed skills, levels, experience and editable corrections |
| `/paths/:id` | Gaps, ordered roadmap, estimates, accept/start/resume |
| `/paths/:id/revisions/:version_id` | Added/removed/reordered/retained diff and accept/cancel |
| `/learn/:path_id/:step_key` | Outline left, lesson middle, tutor/resources right |
| `/progress` | Done/current/next, remaining effort, evidence provenance |
| `/settings` | Study availability, reduced motion, account link and logout |

Use shared layouts/components. On narrow screens collapse side panels. Keep an explicit Back to conversation in the classroom. Optional map is an alternate representation of the saved roadmap, not a second source of truth.

## 6. Delivery tasks

Each task is an independently reviewable slice. Implementation steps include focused failing tests first, then a passing check and a normal commit with relevant decision trailers. Proposed names below are contracts, not existing code.

### Task 1 — Foundation, auth and account isolation (December 6)

**Files:** generated Phoenix application at repo root; `lib/guides/accounts/`, `lib/guides_web/user_auth.ex`, `lib/guides_web/live/workspace_live.ex`, `test/guides_web/live/workspace_live_test.exs`, `Dockerfile`, `.env.example`, `README.md`, `.worklog/README.md`.
**Interfaces:** generated `Accounts.Scope`; workspace mount requires authenticated scope; `GET /health` returns 200 without secrets.

- [ ] Check installed Elixir/OTP, generate Phoenix app in temporary directory and merge without overwriting starter/docs; lock compatible dependencies in mix.lock and record exact versions.
- [ ] Generate authentication and configure PostgreSQL and transactional email; verify real email login on staging.
- [ ] Add tests `anonymous_workspace_redirects`, `logout_ends_access`, `expired_login_token_rejected`: assert redirect to login, protected access lost, expired token refused.
- [ ] Run `mix test test/guides_web/live/workspace_live_test.exs`; observe missing protected-workspace behavior before implementing it.
- [ ] Implement protected workspace shell and configure session-expiry/reconnect behavior; run generated auth tests plus workspace tests until passing.
- [ ] Deploy empty authenticated workspace, exercise two independent sessions; document run/deploy commands and commit with D1 (stack) and D2 (auth/persistence) decisions.

### Task 2 — Durable agent request pipeline (December 6)

**Files:** `lib/guides/ai.ex`, `lib/guides/ai/{provider,openai_provider,validator,generate_worker,agent_request}.ex`, `priv/schemas/`, `priv/prompts/`, request/Oban migrations, `test/guides/ai_test.exs`, `test/support/fake_provider.ex`.
**Interfaces:** AI.request/4, Provider.generate/3 and Validator.validate/3 as defined above; `AI.get_request(scope, id)` returns owned request or `{:error, :not_found}`.

- [ ] Write tests `request_survives_disconnect`, `duplicate_key_reuses_request`, `foreign_request_is_hidden`, `invalid_output_never_ready`, `transient_retry_is_bounded`: assert one durable result, owned visibility and at most two calls.
- [ ] Run `mix test test/guides/ai_test.exs`; confirm failures before implementing request lifecycle.
- [ ] Implement lifecycle, Oban worker, validator and scoped notification; test timeout, refusal, 429 and malformed JSON with fake provider.
- [ ] Run the test file to green; perform real profile/path/lesson calls with candidate accessible model and record latency, schema validity and estimated usage. Set model config from observed results.
- [ ] Commit pipeline and D3 (durability/provider/fallback), including actual prompt/config files with no secrets.

### Task 3 — Conversational profile, goals and editable gaps (December 6)

**Files:** `lib/guides/{skills,profiles,conversations,learning}.ex`, schema modules under matching directories, migrations, `priv/repo/seeds.exs`, `lib/guides_web/live/{workspace_live,profile_live}.ex`, `test/guides/profiles_test.exs`, `test/guides_web/live/discovery_test.exs`.
**Interfaces:** `Profiles.confirm(scope, attrs, expected_version) -> {:ok, profile} | {:error, reason}`; `Learning.confirm_goal(scope, proposal_id) -> {:ok, goal} | {:error, reason}`; `Learning.update_requirements(scope, goal_id, changes, expected_version) -> {:ok, requirements} | {:error, reason}`; `Conversations.append(scope, conversation_id, attrs, client_id) -> {:ok, message} | {:error, reason}`.

- [ ] Test synonym confirmation retains original wording, ambiguous skill asks clarification, custom skill is owner-scoped, mention does not imply proficiency, and each of role/project/stack goals can be confirmed.
- [ ] Run `mix test test/guides/profiles_test.exs test/guides_web/live/discovery_test.exs` and observe missing behavior.
- [ ] Import skills idempotently; implement contexts and agent cards, one focused question at a time, manual outage form and editable gap requirements including no-gap validation suggestion.
- [ ] Run tests to green; verify refresh preserves profile/goal and removing a requirement does not silently restore it.
- [ ] Commit with D4 (taxonomy/confirmation), logging limits and agent steering.

### Task 4 — Roadmap acceptance and minimal progress (December 6)

**Files:** `lib/guides/learning/{path,path_version,path_step,completion_event}.ex`, `lib/guides/learning.ex`, migrations, `lib/guides_web/live/{roadmap_live,progress_live}.ex`, `test/guides/learning_test.exs`.
**Interfaces:** `Learning.accept_path(scope, path_id, version_id, expected_version) -> {:ok, path} | {:error, reason}`; `Learning.complete_step(scope, path_id, step_key, attrs) -> {:ok, event} | {:error, reason}`; `Learning.progress(scope, path_id) -> {:ok, summary} | {:error, :not_found}`.

- [ ] Test invalid prerequisite cycles rejected, total minutes equal step sum, opening roadmap does not accept, explicit completion survives reload, duplicate completion has one effect and foreign path access fails.
- [ ] Run `mix test test/guides/learning_test.exs`; confirm failures.
- [ ] Implement validated drafts, atomic acceptance, active path pointer, ordered roadmap, explicit self-report completion and done/current/next calculation.
- [ ] Run tests to green and demonstrate all five core capabilities using a real generated path, manual completion and a controlled LLM failure.
- [ ] Commit with D5 (path/progress semantics). This is the first complete hackathon entry, before classroom enrichment.

### Task 5 — Generated classroom, quizzes and tutor (December 7)

**Files:** `lib/guides/learning/{lesson,quiz_key,quiz_attempt,evidence,review,learning_position}.ex`, `lib/guides/media/youtube.ex`, migrations, `lib/guides_web/live/classroom_live.ex`, `test/guides/lessons_test.exs`, `test/guides_web/live/classroom_live_test.exs`.
**Interfaces:** `Learning.open_lesson(scope, path_id, step_key) -> {:ok, lesson_or_request} | {:error, reason}`; `Learning.score_quiz(scope, lesson_id, answers, client_id) -> {:ok, attempt} | {:error, reason}`; `Learning.submit_evidence(scope, lesson_id, text, client_id) -> {:ok, evidence} | {:error, reason}`; `Media.YouTube.search(query, opts) -> {:ok, videos} | {:error, reason}`.

- [ ] Test lesson generated once/reused, answer key absent from initial render, fixed quiz score deterministic, tutor receives selected lesson context, failed review does not complete step and missing video leaves lesson usable.
- [ ] Run `mix test test/guides/lessons_test.exs test/guides_web/live/classroom_live_test.exs`; confirm failures.
- [ ] Implement on-demand lesson generation, three-column classroom, persisted attempts/evidence, contextual tutor, last position and optional verified video enrichment.
- [ ] Run tests to green; refresh during generation and exercise offline/reconnect without claiming unsaved work is saved.
- [ ] Commit with D6 (content/evidence), record no-code-execution limitation.

### Task 6 — Adaptation and preserved evidence (December 7)

**Files:** `lib/guides/learning/revisions.ex`, `lib/guides_web/live/revision_live.ex`, `test/guides/revisions_test.exs`, revision prompt/schema files.
**Interfaces:** `Learning.Revisions.preview(scope, path_id, proposal_id) -> {:ok, diff} | {:error, reason}`; acceptance reuses Learning.accept_path/4.

- [ ] Test retained identical criteria preserve completion, changed criteria retain evidence but require new confirmation, removed steps remain archived, stale acceptance fails and cancel leaves active version unchanged.
- [ ] Run `mix test test/guides/revisions_test.exs`; confirm failures.
- [ ] Implement stable keys, criteria fingerprints, explicit diff and optimistic version check inside transaction. Present changed denominator and remaining effort.
- [ ] Run tests to green, verify one missed-day/time-budget revision without resetting progress; commit D7 (adaptation history).

### Task 7 — Motion, accessibility and full failure rehearsal (December 8 morning)

**Files:** `assets/js/hooks/{motion,smooth_scroll,draft}.js`, `assets/js/app.js`, `assets/css/app.css`, shared components/layout, `test/guides_web/live/journey_test.exs`, `docs/qa-checklist.md`.
**Interfaces:** hooks implement mounted/updated/destroyed cleanup; saved reduced-motion setting overrides animation intensity; normal LiveView actions remain usable without animations.

- [ ] Add journey tests for two-user isolation, expired session, retry after bad model output and duplicate submit; run `mix test test/guides_web/live/journey_test.exs` to expose gaps.
- [ ] Implement GSAP chip/card transitions, Flip roadmap changes, optional DrawSVG map and coordinated panel motion using stable DOM identities. Read user-selected motion skills before implementation.
- [ ] Add Lenis only to suitable scrolling surface with one RAF owner; never hijack composer/editor scrolling. Clean up hooks on navigation and respect reduced motion.
- [ ] Verify complete keyboard journey, narrow-screen panels, focus restoration, 1-second latency simulation, disconnect recovery and no lost drafts during DOM updates. Record actual observations in QA checklist.
- [ ] Run full `mix test`, `mix format --check-formatted`, `mix compile --warnings-as-errors`, `MIX_ENV=prod mix assets.deploy`; fix failures and commit D8 (motion/accessibility).

### Task 8 — Release, demo and submission package (December 8 afternoon/evening)

**Files:** `README.md`, `.worklog/README.md`, `AGENTS.md`, `docs/submission.md`, `docs/demo-script.md`, sanitized available agent-session artifacts.
**Interfaces:** clean checkout starts from README; public code and video accessible to judges; max video duration 180 seconds.

- [ ] Rehearse a clean database setup and production release; verify email login, database migrations, real LLM call, saved progress and restart recovery.
- [ ] Audit all five capabilities against product acceptance checklist; check decision trailers/history, actual agent configuration and sanitized session logs.
- [ ] Record a <=180-second screen-only demo showing profile → gaps → timed path → lesson/progress → adaptation/outage. Use transparent prepared state where needed, no fake live AI.
- [ ] Prepare summary/description, Elixir stack field, repository and video links, known limitations and local setup instructions.
- [ ] Submit through the dashboard when explicitly authorized; verify confirmation and links. Target December 8 by 21:00 Lagos. Keep December 9 before 09:00 for contingency, not feature development.

## 7. Dated milestones and scope control

Rebased on December 6: no December 5 implementation is assumed complete. This is an ambitious three-day delivery; the five-capability flow takes precedence over visual breadth.

| Date (Lagos/CET) | Exit condition |
|---|---|
| Dec 6, first work block | Authenticated staging app, real email delivery, PostgreSQL, dependency versions pinned; agent adapter starts |
| Dec 6, remaining work blocks | Five core capabilities work end-to-end with real LLM output, saved progress and outage fallback |
| Dec 7 | Classroom, tutor, quiz/evidence and versioned adaptation work; optional video lookup integrated |
| Dec 8 morning | Feature freeze; access isolation, failure/retry, accessibility and motion checked |
| Dec 8 afternoon/evening | Release rehearsal, work log/config audit, demo and submission package; aim to submit by 21:00 |
| Dec 9 before 09:00 | Contingency and final submission confirmation only |

These are delivery targets, not claims about available developer hours. The critical path is auth/database → durable requests → profile/goal/gaps → path/progress → classroom/revisions → release. A blocked host or email provider must be resolved on day one; do not leave integration discovery for the final evening.

If behind: simplify the map to an ordered list, reduce animation variants, skip automatic lesson prefetch and omit optional videos when discovery fails. Preserve all five capabilities, actual LLM integration, durable progress, account isolation and failure handling. Do not add marketplace, billing, code sandbox, voice, multiple simultaneous paths or multi-agent infrastructure.

## 8. Acceptance and planning review

Coverage: profile/skills/goals/gaps → Task 3; timed roadmap/progress → Task 4; generated lessons/quizzes/tutor/YouTube → Task 5; adaptation/history → Task 6; auth → Task 1; LLM/fallback/durability → Task 2; screens/motion/settings/reconnect → Tasks 3–7; competition evidence → Task 8.

Self-review: interfaces use scope consistently; path acceptance shared between initial and revision flows; provider retries capped once; answer keys server-only; taxonomy distinct from prerequisites; no-gap and custom-skill cases included; provider/hosting access remains a first-task dependency. Actual credentials, selected model and hosting account must be supplied or verified before dependent integration work; no paid service purchase is authorized by this plan.

## Technical references checked while planning

- Phoenix authentication generator: https://phoenix.hexdocs.pm/mix_phx_gen_auth.html
- LiveView JS hook lifecycle: https://phoenix-live-view.hexdocs.pm/js-interop.html
- Oban durable PostgreSQL-backed jobs: https://oban.hexdocs.pm/Oban.html
- Structured model outputs: https://developers.openai.com/api/docs/guides/structured-outputs
- YouTube search: https://developers.google.com/youtube/data/reference/rest/v3/search/list
