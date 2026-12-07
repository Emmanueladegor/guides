# Gu!des work log

Entries were recorded during implementation. Field labels and commit references were normalized on December 7; missing historical deliberation is explicitly identified. The organizer relaxed the line cap, as relayed by the participant. Original wording remains in git history.

| | |
|---|---|
| Stack | Elixir, Phoenix, LiveView; PostgreSQL |
| Interface | Web |
| Coding agent(s) and model(s) | Codex; historical session model identifiers were not recorded in this log and are not inferred |
| LLM used in the agent feature | OpenAI `gpt-5.4-mini`, with a shared $5 test cap |
| Extensions built | Optional CV import, curated video resources, study pacing and progress export |

## Decisions
### D1. Build with Elixir and Phoenix LiveView
- **When:** December 6, before implementation.
- **Area:** Architecture.
- **Context:** Deliver conversational learning with persistent progress in an unfamiliar assigned stack.
- **Options considered:** Rust/Axum or Elixir/Phoenix/LiveView.
- **Choice:** Elixir/Phoenix/LiveView, approved by the participant.
- **Why:** Integrated realtime UI and authentication reduce integration work under the deadline; accepts a new functional programming model.
- **Agent's role:** Compared tradeoffs and wrote plan; participant selected Elixir and asked to begin.
- **Commits:** `4ee5b87`, `f5d6a1b`, `ceba65a`.
- **Looking back:** Generated foundation plus workspace passes 116 tests; preview runs locally.

### D2. Own sessions in Phoenix; persist in PostgreSQL
- **When:** December 6, before implementation.
- **Area:** Authentication/data.
- **Context:** Account-specific learning must survive refresh and AI outages.
- **Options considered:** Phoenix generated auth or external Supabase Auth; local/hosted PostgreSQL.
- **Choice:** Start generated Phoenix auth and local PostgreSQL; keep deployment database configurable for Supabase.
- **Why:** Idiomatic tested starting point without blocking local development on external accounts; hosted provider still needs verification.
- **Agent's role:** Participant suggested Vercel/Supabase as possible services; agent retained them as deployment options, not assumed credentials.
- **Commits:** `4ee5b87`, `ceba65a`.
- **Looking back:** Local auth suite passes; real email/hosting remain unverified.

### D3. Persist AI requests and run durable generation jobs
- **When:** December 6, before request-pipeline implementation.
- **Area:** Agent reliability.
- **Context:** Refreshes, duplicate clicks and provider outages must not lose work or fabricate success.
- **Options considered:** LiveView-bound tasks or database-backed Oban jobs.
- **Choice:** Oban with account-scoped requests, idempotency keys and bounded retries.
- **Why:** Generation survives page navigation; PostgreSQL avoids an extra queue service. Adds migrations and explicit state transitions.
- **Agent's role:** Proposed durability boundaries and failure tests; participant emphasized real agent behavior and failure handling.
- **Commits:** `97e23b4`.
- **Looking back:** Real provider evaluation pending secure API configuration.

### D4. Authentication visual direction and motion
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Architecture and interface
- **Context:** Authentication visual direction and motion.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** use an ultramarine/citrus editorial auth layout with self-hosted DM Sans.
- **Why:** distinct identity while preserving standard, stable auth controls.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `97e23b4`.
- **Looking back:** No retrospective was recorded at the time. Preserve the historical decision rather than inventing one.

### D5. Profile confirmation and build-only AI
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Architecture and interface
- **Context:** live LLM integration comes last; DisabledProvider prevents network calls even if credentials exist.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** persist account-owned skill profiles with optimistic versions and explicit confirmation; taxonomy remains read-only.
- **Why:** synonyms and custom skills must be reviewable, and stale tabs must not overwrite newer work.
- **Agent's role:** implement and test contexts, streamed request history, confirmation and failure fallback.
- **Commits:** `c09e8b9`.
- **Looking back:** profile tests failed before implementation; browser verified signup, saved message failure, manual taxonomy skill and profile reload.

### D6. Gamma color reference
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Architecture and interface
- **Context:** Gamma color reference.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** user requested colors from https://gamma.app/. Sampled live CSS: navy #002253, action #0540ad, vivid blue #0740df, sky #63acf7, cream #faf9f5.
- **Why:** use the requested reference palette while preserving Gu!des layouts and accessible stationary controls.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `c09e8b9`.
- **Looking back:** No retrospective was recorded at the time. Preserve the historical decision rather than inventing one.

### D7. Testable learning flow before live AI
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Testable learning flow before live AI.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** add an explicitly opt-in Elixir sample path and authored sample lessons, labelled preview throughout; no generated or personalized claims.
- **Why:** participant requests working roadmap, classroom and progress now with LLM disconnected. Production generation remains pending.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `59bcd9e`.
- **Looking back:** No retrospective was recorded at the time. Preserve the historical decision rather than inventing one.

### D8. Saved classroom content and honest evidence
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Saved classroom content and honest evidence.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** persist one sample lesson per step/criteria fingerprint; keep quiz keys server-side and score submitted choices deterministically.
- **Why:** saved content stays usable without AI; exercise storage, quiz results and self-reported completion are separate evidence types. Code is never executed.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `a2747d3`.
- **Looking back:** 143 tests pass; browser checked quiz result and saved exercise. Coach questions persist without claiming a response.

### D9. Completion, revisions and display modes
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Completion, revisions and display modes.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** completion/reopening append events; progress counts current step criteria only. Revisions are drafts until accepted, with stale-version rejection.
- **Why:** preserve evidence and explain denominator changes; avoid treating quiz results or page visits as mastery.
- **Agent's role:** Codex implemented the slice and a separate review agent checked code and captures. UI verdict: ship captured layouts; two functional findings fixed with regression coverage.
- **Commits:** `e11ee3d`.
- **Looking back:** both regression tests failed before fixes; 150 tests pass afterward; asset build passes. Desktop 1440px dark and mobile 390px light captures reviewed across roadmap, classroom, progress and workspace.

### D10. Preserve reading orientation across lesson navigation
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Next/Previous lesson patched content but retained the old scroll position, hiding the new heading on mobile.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** a lesson-identity hook moves focus and scroll only when the lesson changes; the existing Lenis owner handles an immediate jump, with native scrolling under reduced motion. Saving work does not reposition the page.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `ed131d1`.
- **Looking back:** 150 Elixir tests and 2 JavaScript navigation tests pass; assets build. Browser replay verified heading focus/visibility on desktop and mobile, with motion enabled and reduced.

### D11. Local console isolation and conversation workspace
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Board uses account-owned saved goal intent, skills, path and progress; it never fabricates AI goals or gaps. Profile panel switches retain unsaved edits; direct profile links open the editor.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** no MutationObserver usage in the app bundle; script-free JSON/plain HTML controls were clean. Removing Phoenix's hidden browser-reload frame stopped new errors; restoring it reproduced the error. An early page error listener did not receive it, so the underlying browser/frame integration stack remains unidentified.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `946cbcf`.
- **Looking back:** 152 Elixir tests and 3 JavaScript tests pass; assets build. Browser checked desktop/mobile panels, saved message follow, profile draft retention and dark mode. Fresh workspace tab has no console errors with reload frame disabled.

### D12. Saved goals, gap comparison and manual roadmap fallback
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** goal-selection and gap-analysis screens connected to roadmap, keeping AI disconnected and current visual design.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** store role/project/stack intent plus user-confirmed requirements. Match starter graph identities (or exact custom names) against confirmed profile levels. Distinguish missing, below-target, unconfirmed and covered-by-self-report; never claim mastery or infer taxonomy prerequisites.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Participant steering: goal-selection and gap-analysis screens connected to roadmap, keeping AI disconnected and current visual design.
- **Commits:** `005f527`.
- **Looking back:** 158 Elixir tests and 3 JS tests pass. Browser verified desktop goal save, graph/custom gap comparison, mobile manual draft acceptance, practice completion, old-path evidence and system-theme persistence. No browser console errors during this flow.

### D13. Learning pace without progress penalties
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** implement the approved plan's study-time preference while live AI remains disconnected.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** account-owned minutes per session and study days per week, with version checks and database bounds. Start values are explicitly unsaved; concurrent tabs cannot silently overwrite preferences.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `c5acbd9`.
- **Looking back:** domain and UI tests failed before implementation. Browser verified save/reload, full-path versus remaining estimates, desktop light and narrow-screen dark forms; measured no horizontal overflow and no console errors. Automated release totals recorded in QA notes.

### D14. Progressive study setup and compact workspace navigation
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** softer text fields, rising step transitions, collapsible sidebar, gradients and a more spacious outline/content/companion classroom.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** progressively enhance the existing saved pace form into minutes → days → review. Validate each field before advancing; keep both inputs mounted, preserve Back values, and persist only on explicit Save. GSAP entrance has reduced-motion and teardown handling; existing Lenis remains the only scroll owner.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Participant steering: softer text fields, rising step transitions, collapsible sidebar, gradients and a more spacious outline/content/companion classroom.
- **Commits:** `dbc551f`.
- **Looking back:** full Elixir suite and JS checks; browser reviewed desktop classroom, mobile workspace and dark/reduced-motion study flow, Back retention and collapsed navigation. No console errors observed. No AI or videos fabricated; LLM remains disconnected.

### D15. Workspace resume and classroom orientation
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** continue Creatify/Udacity-inspired refinement with AI disconnected.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** direct resume card on the learning board; saved goal takes precedence over older profile intent. Conversation width, composer and artifact styling follow the existing design.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Participant steering: continue Creatify/Udacity-inspired refinement with AI disconnected.
- **Commits:** `cf4542d`.
- **Looking back:** new outline test failed before implementation. Browser tested board → resume → classroom, mobile anchors/focus, completion 1/2 → 2/2 → reopening 1/2, preserved evidence, desktop light and narrow dark layouts. No observed console errors or horizontal page overflow.

### D16. Resume classroom work without overwriting drafts
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Saved exercises can be copied into an empty editor. Restore looks up entries within the current account and lesson, rejects other entry kinds and refuses to overwrite nonempty drafts. Original evidence stays immutable.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** lesson-keyed transient LiveView drafts for exercises/questions during classroom navigation. Explicit Save remains the persistence boundary; leaving or refreshing loses unsaved drafts and the exercise form states this.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `382b8a1`.
- **Looking back:** draft navigation test failed before implementation. Browser verified lesson isolation, draft recovery, save/restore and overwrite protection on desktop and narrow layout; no observed console errors or horizontal overflow.

### D17. Softer controls and left navigation at every size
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** remove colored textbox borders, reduce heavy blue, retain a left sidebar instead of horizontal navigation.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** borderless soft-shadow inputs, neutral focus shadows, slate-blue actions and pale selected surfaces. Mobile mounts a compact left rail; expansion overlays content instead of squeezing it.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Participant steering: remove colored textbox borders, reduce heavy blue, retain a left sidebar instead of horizontal navigation.
- **Commits:** `c778f96`.
- **Looking back:** failing mobile-default hook test now passes. Browser checked vertical rail, expand/collapse, board → classroom, zero-width field borders, shadows, desktop layout and no mobile page overflow; no console errors observed. LLM remains disconnected.

### D18. Find saved classroom work by type
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** refine saved evidence retrieval while provider-dependent features remain deferred under the user’s LLM-last instruction.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** All, Exercises, Questions and Activity filters within the existing companion. Reads stay account/lesson scoped; switching lessons resets the filter. All writes refresh the selected category without changing saved evidence or progress semantics.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `a50cdfd`.
- **Looking back:** failing filter test first, then 169 Elixir tests and 8 JS checks. Browser verified empty Questions, save → visible question, exercise isolation, expanded saved text, desktop/mobile layouts and no console errors or horizontal overflow. LLM remains disconnected.

### D19. Review manual path changes without losing evidence
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Progress history resolves readable lesson titles across versions. Changed criteria require fresh completion; unchanged criteria preserve it. Editor receives keyboard focus, fields retain borderless shadows.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** edit effort and completion criteria on manual roadmaps, then review a version before explicit acceptance. Keep server-owned keys/outcomes and optimistic revision checks; reject invalid estimates and stale tabs.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `e4b1f5c`.
- **Looking back:** failing LiveView tests before implementation; desktop revision 50→55 minutes retained 1/2 completion, mobile cancel did not save. Progress titles and classroom resume verified, no overflow at 390px or observed console errors. Full suite 172 Elixir / 8 JS passes.

### D20. Prepare release and real-mail configuration without enabling AI
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Prepare release and real-mail configuration without enabling AI.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Phoenix-generated release/migration helpers and environment-only Resend sender configuration. Production requires mail settings rather than silently capturing login mail; development/test adapters stay local. No provider account provisioned or mail sent.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `91003b4`.
- **Looking back:** configurable-sender test failed before implementation, then passed with the 172-test suite; production assets/release assembled locally. Generated output excluded from git. A local macOS build is not a hosted/Linux deployment.

### D21. Make orientation consistent across the learning journey
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Accepted roadmaps expose the next lesson and completed/current/upcoming states; draft revisions do not inherit active-path progress. Test failed before implementation, then 173 Elixir tests and 8 JS checks passed.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** shared grouped left menu, compact account disclosure and one header for display controls. Preserve classroom outline, panel draft behavior and established palette. Mobile expanded menu is bounded to the viewport.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `6da07a4`.
- **Looking back:** No retrospective was recorded at the time. Preserve the historical decision rather than inventing one.

### D22. Explicit OpenAI skill-discovery activation
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** User authorized connecting OpenAI. API credentials are not configured locally; subscription eligibility and key setup remain user-owned. No account identity or credential recorded.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** AI_PROVIDER=openai opt-in with required key/model; default remains disabled and tests ignore shell activation. Hidden-input terminal launcher stores no secret file and prevents a second server on the same port.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `6891f91`.
- **Looking back:** No retrospective was recorded at the time. Preserve the historical decision rather than inventing one.

### D23. Introduce the product before the workspace
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** User requested an Attio-inspired app preview, GSAP/Lenis landing page, signed-in welcome and sun/moon-only display controls. Built a public LiveView homepage with four explicitly illustrative tour screens and account-aware signup/return actions.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** User requested an Attio-inspired app preview, GSAP/Lenis landing page, signed-in welcome and sun/moon-only display controls. Built a public LiveView homepage with four explicitly illustrative tour screens and account-aware signup/return actions.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `2c6e546`.
- **Looking back:** landing tests failed before implementation; 176 Elixir / 9 JS checks pass. Desktop/mobile tour, anchor focus, welcome and route return reviewed with no console errors or horizontal overflow. No live AI calls made or claimed.

### D24. Richer workspace color roles
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** User requested purple, green and orange. Violet owns actions, aubergine owns navigation, citrus marks selected destinations, green marks progress and orange warms highlights. Keep readable lesson surfaces and borderless fields.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** User requested purple, green and orange. Violet owns actions, aubergine owns navigation, citrus marks selected destinations, green marks progress and orange warms highlights. Keep readable lesson surfaces and borderless fields.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `2b19310`.
- **Looking back:** 176 Elixir tests and asset build pass. Public tour reviewed on desktop and mobile in light/dark themes; no console errors or horizontal overflow observed. This pass changes presentation only.

### D25. Keep quality evidence tied to the five capabilities
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** User prioritizes offline testing before spending API credits. Added a release checklist mapping existing tests to demo gates, WCAG 2.2 AA and OWASP ASVS references, and a three-minute rehearsal sequence.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** User prioritizes offline testing before spending API credits. Added a release checklist mapping existing tests to demo gates, WCAG 2.2 AA and OWASP ASVS references, and a three-minute rehearsal sequence.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `7f07ce7`.
- **Looking back:** 176 Elixir tests and 9 JavaScript checks pass without live model calls. Full manual standards audit and real-agent demo remain explicitly pending; automated passes are not certification.

### D26. Guided entry before the learning workspace
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** User testing exposed a misleading tour CTA, crowded navigation and inconsistent auth. Researched staged questions, progressive disclosure, answer review and modal accessibility; recorded the revised journey in docs/product/guided-journey.md.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Use resumable, staged skills and goal questions before opening the learning workspace; record the design before implementation.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `d7a5cb3`.
- **Looking back:** No retrospective was recorded at the time. Preserve the historical decision rather than inventing one.

### D27. Implement the focused offline journey
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Added authenticated, durable skills/goal/rhythm questions, review, local practice path and explicit acceptance into classroom. Three main nav items replace the crowded menu; login uses branded SVG motion and a single password form with email recovery.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Persist guided setup with review and explicit path acceptance. Keep target selection manual while the LLM is disconnected.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `b9f65f8` (original implementation omitted its trailer; see audit below).
- **Looking back:** fixed stale settings overwrite with baseline checks and explicit replacement; fixed post-plan version race by returning the transaction snapshot. Regression tests observed RED before fixes. 182 Elixir and 11 JS tests pass; desktop/mobile browser flow checked. Google OAuth and generated recommendations remain pending.

### D28. Fresh learner entry and bounded API testing
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Reset only the synthetic learner’s learning records at their request; preserved login and created separate QA credentials outside the repo. Default login now resumes /continue, which sends fresh users to /start.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Resume fresh learners in setup and reserve five cents atomically per model attempt within a persistent shared five-dollar test cap.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `55860b6`.
- **Looking back:** No retrospective was recorded at the time. Preserve the historical decision rather than inventing one.

### D29. Repair API launcher before key entry
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Single-quote the literal $5 notice so strict Bash does not expand a missing positional argument. A PTY regression test reproduces the failure then verifies startup with mock executables, no network and no exposed credentials.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Quote the literal budget notice so the strict-shell launcher does not expand it as a positional parameter.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `6259c9c`.
- **Looking back:** No retrospective was recorded at the time. Preserve the historical decision rather than inventing one.

### D30. Verify the live connection without contaminating learner data
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** One live skill-discovery request from a separate QA account succeeded on its first attempt, persisted across reload and reserved $0.05 of the $5 allowance. No further paid request was sent.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Run one live discovery request in a separate QA account, preserving the learner account and recording observed failure modes.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `ce1aa7b`.
- **Looking back:** No retrospective was recorded at the time. Preserve the historical decision rather than inventing one.

### D31. Connect reviewed AI planning and saved lessons
- **When:** 2026-12-06 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Connect reviewed AI planning and saved lessons.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Generate reviewed roadmap proposals and persisted lessons through the real provider, with validation, account scoping and server-side quiz grading.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `ea0ef3c`.
- **Looking back:** No retrospective was recorded at the time. Preserve the historical decision rather than inventing one.

### D32. Conversational setup and local CV reading
- **When:** 2026-12-07 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Conversational setup and local CV reading.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Use conversational single-question setup and read PDF/TXT CV content locally before reviewed extraction.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `bda3713`.
- **Looking back:** No retrospective was recorded at the time. Preserve the historical decision rather than inventing one.

### D33. Extract CV skills directly; make corrections free and visible
- **When:** 2026-12-07 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Extract CV skills directly; make corrections free and visible.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Extract skills directly from bounded CV content, keeping proposed skills editable and reviewable.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `360dee9`.
- **Looking back:** No retrospective was recorded at the time. Preserve the historical decision rather than inventing one.

### D34. One coordinated GSAP and Lenis motion system
- **When:** 2026-12-07 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** User asked for authored experience beyond literal suggestions. Use one GSAP-driven Lenis owner for journey navigation, directional question timelines, bounded choice staggers, Flip chip reflow and chapter-based map progress. Preserve native touch/nested controls and reduced motion; no extra LLM calls.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Coordinate guided setup animation through the existing GSAP/Lenis lifecycle rather than adding another scroll owner.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `610be16`.
- **Looking back:** No retrospective was recorded at the time. Preserve the historical decision rather than inventing one.

### D35. Align discovery contracts and propose supported foundations
- **When:** 2026-12-07 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Align discovery contracts and propose supported foundations.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Correct CV extraction contracts and infer supporting skills as reviewable proposals rather than confirmed proficiency.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `2687292`.
- **Looking back:** No retrospective was recorded at the time. Preserve the historical decision rather than inventing one.

### D36. Visible journey back navigation
- **When:** 2026-12-07 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Add a sticky header arrow for skill review, pending/failed extraction and later questions; initial input has Home. Back preserves typed skills and makes no paid request. LiveView regressions reproduced before fix.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Keep the header back arrow available while discovery is pending or failed, without making extra AI calls.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `840f547`.
- **Looking back:** No retrospective was recorded at the time. Preserve the historical decision rather than inventing one.

### D37. Goal-led AI planning and stable saving feedback
- **When:** 2026-12-07 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Goal submission automatically requests a proposal; review leads to study time and a saved roadmap. Back reuses reviewed focus; goal changes clear obsolete targets. Manual target entry remains for disconnected mode.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Let AI propose learning requirements from the stated goal before the learner chooses pace and accepts a path.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `372b3d5`.
- **Looking back:** No retrospective was recorded at the time. Preserve the historical decision rather than inventing one.

### D38. Connected gaps, honest progress and curated video resources
- **When:** 2026-12-07 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Add GSAP milestone routes to proposed focus, accepted roadmap and classroom, with visible gap labels, current/done/upcoming states and a destination flag. Completion criteria use green check icons without claiming completion. Guidance is smaller and italic.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Add connected gap timelines and curated optional videos with explicit provenance, completion states and reduced-motion support.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `8334d63`.
- **Looking back:** No retrospective was recorded at the time. Preserve the historical decision rather than inventing one.

### D39. Visible comparison and portable progress
- **When:** 2026-12-07 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Bring current versus required levels, gap status and starter-graph provenance into journey and matching roadmap. Scope comparisons to the goal that produced the path; keep custom skills explicit and unknown proficiency unconfirmed. No learner data changes.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Show current/required skill comparisons and provide a pace-based next session plus an export that excludes raw answers.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `10fe5e9`.
- **Looking back:** No retrospective was recorded at the time. Preserve the historical decision rather than inventing one.

### D40. Contain provider exceptions and document idiomatic Elixir choices
- **When:** 2026-12-07 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Participant shared organizer guidance emphasizing idiomatic core code, agent steering and graceful AI failure. They also relayed removal of the work-log line cap.
- **Options considered:** Rescue the entire Oban job, depend only on job retries, or contain unexpected adapter failures at the provider call.
- **Choice:** Narrow provider-call rescue and result-shape checks return a terminal provider_error. Keep database errors and process supervision visible to Oban. Existing transient response retries remain bounded.
- **Why:** A failed external call must not block future learner requests or expose raw provider details. Broad rescue would conceal database and implementation failures.
- **Agent's role:** Inspected supervision and context boundaries, wrote a failing reproduction, applied the narrow fix and verified new requests are allowed afterward. Participant supplied the judging emphasis and prioritized reliability over more decorative features.
- **Commits:** `ddc4d41`.
- **Looking back:** 214 Elixir tests and asset build pass. No learner account writes, live API calls or deliberate production failures. The release includes a focused review document and a three-minute recording checklist; live recording remains pending.

### D41. Make completed timeline stages visible
- **When:** 2026-12-07 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Participant identified empty foundation and earlier-stage circles during acceptance testing and supplied a Proxify reference.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Derive setup checks from passed chapters and lesson checks from recorded completion; clear them when returning or reopening.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `afe10ca`.
- **Looking back:** 216 Elixir tests passed, asset build passed, and diff whitespace checks passed. Learner CV-upload acceptance remains next.

### D42. Resolve catalogue identities before validating AI plans
- **When:** 2026-12-07 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Participant's CV-derived Microsoft platform profile plus SPFx/React experience and forward-deployed AI goal repeatedly failed gap analysis. Three existing requests each failed after two attempts in about 24 seconds.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Initially canonicalize generated labels from valid catalogue IDs. D50 later narrows this rule after a live semantic mismatch.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `3b9000d`.
- **Looking back:** 218 tests and asset build passed. Live retry of the participant's unchanged saved scenario succeeded on attempt one in about two seconds, showing AI Engineering, RAG and Azure with SPFx-related reasoning. Proposal left unaccepted for participant review.

### D43. Clarify classroom results, final steps and sidebar hierarchy
- **When:** 2026-12-07 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Participant found quiz results detached from unselected-looking answers and final-lesson navigation confusing. Added tests reproducing missing selected-state feedback and missing end-of-path guidance.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Restore selected quiz answers with inline verdicts, clarify final-step navigation, and reduce sidebar goal typography.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `c42f51a`.
- **Looking back:** 220 Elixir tests, 21 JavaScript tests and asset build passed. Browser verified existing saved right/wrong selections, icons and actual green/red border colors plus smaller sidebar typography. No learner attempts or progress were changed during verification.

### D44. Keep overall familiarity separate from individual proficiency
- **When:** 2026-12-07 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Investigated the participant's one-lesson path. The AI proposed RAG, MS 365 and AI Engineering, but setup assigned the overall intermediate answer to all 20 CV skills. The deterministic gap calculation then correctly excluded two incorrectly rated skills.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Keep each skill level unknown unless individually assessed; overall familiarity and AI tool usage cannot establish implementation proficiency.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `943266e`.
- **Looking back:** reproduced the original failure in a regression test, then verified three retained steps, confirmation gaps, acceptance and completion. Reproduced old-cache reuse before fixing it. All 221 Elixir tests and asset build pass.

### D45. Reduce goal typography and clarify learning-page copy
- **When:** 2026-12-07 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Replaced the full learner goal as the roadmap heading with Your learning path. Preserved the full text below it at regular 16px desktop / 14px mobile, bounded reading width and safe wrapping. Applied the same goal treatment to progress, goals and setup review; page headings now top out at 32px in the shared path header.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Use a short roadmap heading and readable goal paragraph; limit conversation request rendering to skill discovery to prevent workspace crashes.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `5cff49c`.
- **Looking back:** 222 Elixir tests pass; asset build passed. Browser checked roadmap, progress, gaps, schedule, setup and workspace at desktop and 390px widths without horizontal overflow. Visually inspected roadmap desktop/mobile and desktop progress/workspace.

### D46. Verify typed learning and provide a planning-outage alternative
- **When:** 2026-12-07 (date verified from git during this audit).
- **Area:** Learning workflow
- **Context:** Participant asked for a real LLM typed-input test and useful recovery when AI is unavailable. Used an isolated QA account; preserved the participant's accepted path and work.
- **Options considered:** Alternatives were not recorded at decision time; none are retrospectively asserted.
- **Choice:** Remove the preference for three AI requirements and add optional manual continuation after planning failure, preserving saved answers and existing lessons.
- **Why:** A separate rationale was not recorded; the original context and implementation are retained in the linked commit.
- **Agent's role:** Specific steering was not recorded in this entry. See original implementation and available QA notes.
- **Commits:** `82a5fa5`.
- **Looking back:** reproduced the missing fallback and obsolete-cache reuse in failing tests, then passed all 223 Elixir tests. Controlled timeout regression continues through manual selection, pacing, review and path acceptance without another model request.

### D47. Preserve history and disclose work-log gaps
- **When:** Day 4, December 7, during the participant's work-log review.
- **Area:** Documentation and traceability.
- **Context:** The participant restated the required template and commit-link rules. An audit found incomplete fields and malformed or missing historical trailers.
- **Options considered:** Rewrite old commit messages; add verified references and disclose exceptions in a new commit.
- **Choice:** Preserve history, add existing commit hashes and missing dates, and document the exceptions explicitly.
- **Why:** The brief prohibits history rewriting. A later reference improves navigation but cannot retroactively satisfy an omitted trailer. Historical alternatives not recorded at the time remain unknown.
- **Agent's role:** The participant challenged adherence to the supplied process. Codex inspected the log and commit bodies, acknowledged omissions and added verifiable references without claiming full compliance.
- **Commits:** `ed4fbc0`.
- **Looking back:** Use the full template and validate trailers before every implementing commit. Audit should have happened earlier.

### D48. Generate transferable explanations and bounded practice activities
- **When:** Day 4, December 7, before implementation.
- **Area:** Learning content and agent validation.
- **Context:** The participant asked for cross-skill explanations and actual short activities instead of dividing total lesson time into estimates.
- **Options considered:** Maintain static analogy/activity templates; ask for free-form prose; generate structured content validated by Elixir.
- **Choice:** Generate evidence-linked transfer explanations and timed actions as part of each new lesson. Validate references against supplied profile names and durations against saved session minutes.
- **Why:** Supports arbitrary goals without imposing AI/RAG topics. Structured checks prevent invented source skills and over-budget activities; semantic teaching quality still requires review. Existing saved lessons are preserved.
- **Agent's role:** Participant selected the two extensions. Codex reviewed the starter kit and proposed integrating them into existing lessons rather than adding another workflow or automatic completion.
- **Commits:** `d319bea`
- **Looking back:** Live non-RAG testing generated source-skill connections and a 5+7+5+3-minute activity. Saved notes survived reload without completion. Generated code/prose still need review; prompts were tightened after spotting incomplete syntax and repetitive resume guidance. 226 Elixir tests and assets passed.
### D49. Check the starter contract and enforce log structure
- **When:** Day 4, December 7, before adding the documentation check.
- **Area:** Submission verification and development tooling.
- **Context:** The participant requested a starter-kit audit and compliance with the complete work-log template.
- **Options considered:** Leave narrative entries and rely on manual reminders; normalize explicit fields and add a repeatable checker; rewrite historical commits.
- **Choice:** Normalize fields, preserve disclosed historical omissions, and check decision order, required fields, commit references and exact new trailers. Do not rewrite history.
- **Why:** A repeatable check catches new omissions. Historical missing alternatives and trailers remain disclosed limitations that cannot honestly be repaired retroactively.
- **Agent's role:** Participant required the audit. Codex compared the cloned README, stack tiers, work-log template and unchanged taxonomy with the application, then recorded implementation and submission gaps separately.
- **Commits:** `d319bea`
- **Looking back:** The log now follows the field structure, but historical entries without recorded alternatives are not claimed substantively compliant. Add this check at project start next time.

### D50. Preserve custom skills when generated catalogue identities disagree
- **When:** Day 4, December 7, during live verification before this fix.
- **Area:** Gap analysis validation.
- **Context:** A real Elixir/Phoenix goal produced Elixir criteria paired with Golang's catalogue ID. Elixir is absent from the supplied graph; blindly trusting IDs mislabeled the step.
- **Options considered:** Always trust valid IDs; reject every name mismatch; resolve exact names and explicit aliases, preserving unmatched names as custom skills.
- **Choice:** Reject nonexistent IDs, prefer exact catalogue names, resolve explicit known aliases, and remove unrelated valid IDs from custom names.
- **Why:** Keeps the requested subject without silently inventing taxonomy equivalence. Custom skills remain visibly distinct. This refines D42's overly broad ID-authoritative rule.
- **Agent's role:** Codex caught the mismatch in a live non-RAG scenario requested by the participant and added a regression before correcting resolution.
- **Commits:** `d319bea`
- **Looking back:** Referential validity alone does not establish semantic identity. The new rule preserves the generated topic while still validating graph references.

## Traceability audit, December 7

This audit adds verified commit references and missing dates to existing entries. It does not claim these fields were filled in at the original decision time. Original entries remain available in git history.

- D1 through D46 each have an entry. The file grew across implementation commits rather than being written at the end.
- Historical trailer exceptions: `4ee5b87` and `ceba65a` separate D1/D2 trailer blocks with blank lines; `97e23b4` combines D3/D4 and extra prose; `c09e8b9` combines D5/D6; `005f527` includes extra prose after D12; `b9f65f8` carries D27 but has no Decision trailer. These do not meet the supplied exact trailer format. No squash, rebase, amendment or force push was used to conceal them.
- Older entries originally used narrative bullets and omitted explicit options, area, agent-role or retrospective fields. They now use the required field labels, with unrecorded details identified. Treat those as documentation gaps, not proof that alternatives were weighed. Do not invent historical deliberation to complete a template.
- Future decisions must use the full supplied template, be logged with or before their first implementation, and have one exact `Decision: Dn` trailer per decision on every implementing commit. Commit hashes can be filled in by a subsequent documentation commit.
- Audit method: read full commit bodies, map each decision to tagged commits, and inspect the work-log file history. The D27 exception was confirmed directly in its original commit.

### D51. Align CV upload limits and acknowledge rejected imports

- **When:** day 4
- **Area:** input validation and failure feedback
- **Context:** Recording rehearsal rejected an ordinary four-page PDF because its extracted text exceeded the server's 16 KB limit while the browser allowed 100 KB. The pending message remained after rejection.
- **Options considered:** Keep the smaller limit and require shortened CVs; truncate documents and risk losing later skills; accept the complete bounded extraction consistently.
- **Choice:** Allow up to 100 KB for CV draft text and skill discovery, retain 20 KB for other AI operations, and return an explicit import acknowledgement to the browser.
- **Why:** Preserve later experience sections within the existing browser bound. Larger CVs cost more input tokens; request budgeting and document limits still apply.
- **Agent's role:** The participant requested a real CV rehearsal and clean screen recording. The agent reproduced both failures before changing validation and status handling. The private CV remains outside git and public footage.
- **Commits:** `935f367`.
- **Looking back:** Aligning boundary limits is preferable to silent truncation. Regression tests use synthetic text, not the participant's CV.

### D52. Separate skill identity from level comparison

- **When:** day 4
- **Area:** interface
- **Context:** The participant identified cramped, uneven Current and Required labels in the gap review. Long skill names and status badges competed for the same row.
- **Options considered:** Shrink the existing three-column row; place level comparisons in a full-width row with equal columns and separate status badges.
- **Choice:** Use equal current/required cells, distinct tinted labels, and a separate skill/status row that stacks on small screens.
- **Why:** Preserve readable values and consistent alignment without making skill names smaller. The trade-off is slightly taller cards.
- **Agent's role:** The participant flagged the issue during recording. Codex adjusted the shared comparison component and checked responsive rendering.
- **Commits:** `a32c7db`.
- **Looking back:** Comparison values deserve their own space, especially for long catalogue names.


### D53. Separate starting a path from resuming accepted learning

- **When:** day 4
- **Area:** navigation and demo workflow
- **Context:** Signing in changed the landing button to Continue my learning even when the account had no path. This made the first-run journey misleading.
- **Options considered:** Change the hero label only when a path exists; keep a consistent build action and place resume in the account menu.
- **Choice:** Keep Build my learning path on the landing page, route it to setup, and show Continue my learning in the account menu only for an owned, selected, accepted path.
- **Why:** Account authentication is not evidence that learning has started. Resume remains available without replacing the main starting action. A scoped existence query adds a small header-render cost.
- **Agent's role:** The participant rejected the confusing recording and specified the desired landing-to-skills flow. Codex added failing navigation tests before implementing the change and is recording the real flow again.
- **Commits:** `544ca90`.
- **Looking back:** A consistent primary action and a conditional resume action make first-time and returning states explicit.

### D54. Keep autosave feedback independent of page patches

- **When:** day 4
- **Area:** interface reliability and documentation
- **Context:** The participant saw the saved footer flicker in the real demo. Browser sampling showed LiveView removing the saving class within about 20 milliseconds during input updates. The README also mixed current features with old AI-disabled milestones.
- **Options considered:** Reapply the panel class after every patch; isolate a status hook and use explicit persistence acknowledgements. For documentation, retain chronological notes inline or separate current capabilities from history.
- **Choice:** An ignored, accessible status element owns its spinner and text. The server acknowledges persisted field values; newer dirty text cannot be marked saved by an older reply. Brief typing pauses stay in one saving state. The README lists all five capabilities, extensions and limitations, with historical notes in a separate file.
- **Why:** Stable feedback must reflect actual persistence without blinking on every patch. A short settling interval trades immediate confirmation for readability. Current documentation should not contradict enabled live AI behavior.
- **Agent's role:** The participant identified the visual bug and emphasized an LLM doing real work. Codex reproduced the flicker, wrote a failing persistence-event test, and separated real model operations from manual progress, saved questions and curated media in the README.
- **Commits:** `4d703a7`.
- **Looking back:** Save feedback belongs to the persistence lifecycle, not the question animation lifecycle. Keep explicit errors and reduced-motion support as the interface evolves.

### D55. Show CV import and revision consequences within the submission demo

- **When:** day 4
- **Area:** submission evidence and release
- **Context:** The participant requested CV upload and path revision in the final demo, labels for all five core capabilities, and the submission code on main. The video must remain under three minutes and be reviewed before upload.
- **Options considered:** Add scenes to the existing cut and exceed the limit; accelerate playback; rewrite the narration and replace redundant footage while preserving normal playback.
- **Choice:** A 2:55 Remotion edit with simple capability headings, a separate CV example, and a real revision that reopens a completed step while preserving history. Keep the missing-key test explicit. Fast-forward main to retain implementation history.
- **Why:** The evidence covers both extensions and failure behavior without claiming unseen functionality. Shortening repeated scenes preserves readable interactions, though the video cannot show every setting. Full HD export uses existing 900p captures, not a claimed native 4K recording.
- **Agent's role:** The participant insisted on smooth pacing, visible core capabilities, CV and revision evidence, and review before publication. Codex recorded the new interactions, tested the revision outcome, regenerated the narration and prepared the release checks and coverage table, and corrected the README CV text limit to match the existing 100 KB implementation.
- **Commits:** `87bd13e`.
- **Looking back:** Keep the review gate and truthful test disclosures. With more time, capture native 1080p source footage and provide a separate longer tutorial rather than overloading the submission video.

### D56. Run the submission checks on GitHub

- **When:** day 4
- **Area:** testing and delivery
- **Context:** The participant asked whether tests were included and requested a final code review before submission. Tests existed locally, but the public repository had no automated checks on pushes or pull requests.
- **Options considered:** Rely on recorded local test results; add a read-only GitHub Actions workflow with an isolated PostgreSQL service; add a broader deployment pipeline.
- **Choice:** Run compilation, non-mutating formatting checks, Elixir tests, browser-hook tests, asset builds, launcher tests and decision-log validation on GitHub. Fetch full history and check the actual PR head for decision trails. Keep live OpenAI calls outside CI.
- **Why:** Judges and contributors can inspect repeatable checks without an API key or access to the local machine. A single supported runtime keeps execution modest; cross-version and production deployment testing remain separate work.
- **Agent's role:** The participant requested concrete improvements before submitting. Codex reviewed the AI boundary and test setup, identified the missing CI workflow, clarified unit versus integration evidence and the distinct CV intake/provider bounds, updated the completed demo status without exposing its unlisted URL, and preserved the demonstrated product behavior.
- **Commits:** `1fe0503`.
- **Looking back:** Automating existing checks is a safer final change than restructuring large LiveViews immediately before submission. Add a runtime matrix and broader operational tests after the hackathon.

### D57. Publish selected native session evidence without private context

- **When:** day 4
- **Area:** submission evidence and privacy
- **Context:** The final checklist still marked native agent logs as pending, although configuration and decision history were present. The participant requested a completeness check before submission.
- **Options considered:** Publish raw session logs; publish only retrospective notes; export a reviewed selection of actual participant messages and visible agent replies.
- **Choice:** Publish eight original message excerpts with UTC timestamps and an explicit selection disclaimer. Exclude private paths, account identifiers, CV content, tool output and internal reasoning. Update the dated audit with current release status and ignore Python test caches.
- **Why:** Authentic corrections demonstrate how the participant steered the agent without exposing unrelated personal data. A selective export offers less context than a full transcript, so outcomes remain linked to code and test evidence.
- **Agent's role:** The participant asked whether everything was covered. Codex compared the starter checklist, found the pending export, selected and reviewed native messages, and kept historical work-log omissions visible.
- **Commits:** `1a6142e`.
- **Looking back:** Export privacy-reviewed evidence during development rather than waiting for the submission audit. Never reconstruct missing historical records.

### D58. Explain inferred skills at the point reviewers assess the product

- **When:** day 4
- **Area:** documentation and submission
- **Context:** The participant requested an explanation of the Inferred label so judges understand why suggested skills do not establish expertise. They approved the corrected demo for upload.
- **Options considered:** Leave the label unexplained; explain it only in the submission text; document its purpose and enforcement in the README with test evidence.
- **Choice:** Add a README section distinguishing contextual suggestions, user review and proficiency, linked to the existing validator tests. Retain the approved demo as an unlisted upload and share its URL directly.
- **Why:** Reviewers can check the rationale against code. This documents existing behavior without introducing a late product change or publishing the unlisted link in the repository.
- **Agent's role:** The participant asked for this explanation and approved the video. Codex checked the label rendering and validator test before describing the behavior, and used the approved cut for upload.
- **Commits:** Pending the first documentation commit.
- **Looking back:** Keep provenance labels and proficiency separate, and explain both in the product documentation.
