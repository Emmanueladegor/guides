# Gu!des work log

Decision entries were recorded during implementation. Field labels and commit references were normalized on December 7. A subsequent evidence recovery restored technical direction from the original entries and added explicitly marked reconstructed comparisons and current reflections. Those additions are retrospective, not a claim that the original entries contained every required field. The organizer relaxed the line cap, as relayed by the participant. Original wording remains in git history. Test counts and pending work in older entries describe their state at that time; the README records current behavior.

The main engineering choices are D1–D3 (stack, accounts and durable jobs), D9/D19 (revision history), D12 (gap comparison), D35/D44 (inference and proficiency), D40/D46 (AI failure recovery), D48/D50 (generated content validation) and D54/D56 (saving reliability and automated checks). Existing smaller decisions retain their IDs so earlier commit links remain valid.

| | |
|---|---|
| Stack you built in | Elixir, Phoenix, LiveView; PostgreSQL |
| Interface (API, CLI, UI, other) | Web |
| Coding agent(s) and model(s) | Codex; `gpt-6-astra` recorded in the native session metadata. This identifies the primary session, not an independently verified model inventory for every subagent |
| LLM used in the agent feature | OpenAI `gpt-5.4-mini`, with a shared $5 test cap |
| Extensions built, if any | CV import, transferable-skill explanations, timed activities, path revisions, saved practice, curated videos and progress export |

## Note for reviewers

The final submission review found that the work-log process had not been followed consistently: several early entries lacked the full template fields, and six implementation commits had missing or incorrectly formatted decision trailers. Decisions were recorded as the project developed, but their documentation and commit tagging needed correction.

The remedy was to check the original entries and implementation history, add verified commit references, and recover technical rationale and steering. Comparisons and reflections added on December 7 are explicitly marked retrospective. The original commits remain unchanged to respect the instruction against rewriting history. The detailed exceptions and recovery sources are listed under [Anything else](#anything-else).

A repository check now verifies required fields, decision IDs, commit references and exact trailers outside the listed historical exceptions, and runs in GitHub CI. This improves traceability and prevents the same structural omissions in subsequent commits; it does not turn retrospective additions into contemporaneous records. The process lesson is to enforce the template and trailer checks from the first implementation commit.

## Decisions
### D1. Build with Elixir and Phoenix LiveView
- **When:** Day 3, December 6, before implementation.
- **Area:** Architecture.
- **Context:** Deliver conversational learning with persistent progress in an unfamiliar assigned stack.
- **Options considered:** Rust/Axum or Elixir/Phoenix/LiveView.
- **Choice:** Elixir/Phoenix/LiveView, approved by the participant.
- **Why:** Integrated realtime UI and authentication reduce integration work under the deadline; accepts a new functional programming model.
- **Agent's role:** Compared tradeoffs and wrote plan; participant selected Elixir and asked to begin.
- **Commits:** `4ee5b87`, `f5d6a1b`, `ceba65a`.
- **Looking back:** Generated foundation plus workspace passes 116 tests; preview runs locally.

### D2. Own sessions in Phoenix; persist in PostgreSQL
- **When:** Day 3, December 6, before implementation.
- **Area:** Authentication/data.
- **Context:** Account-specific learning must survive refresh and AI outages.
- **Options considered:** Phoenix generated auth or external Supabase Auth; local/hosted PostgreSQL.
- **Choice:** Start generated Phoenix auth and local PostgreSQL; keep deployment database configurable for Supabase.
- **Why:** Idiomatic tested starting point without blocking local development on external accounts; hosted provider still needs verification.
- **Agent's role:** Participant suggested Vercel/Supabase as possible services; agent retained them as deployment options, not assumed credentials.
- **Commits:** `4ee5b87`, `ceba65a`.
- **Looking back:** Local auth suite passes; real email/hosting remain unverified.

### D3. Persist AI requests and run durable generation jobs
- **When:** Day 3, December 6, before request-pipeline implementation.
- **Area:** Agent reliability.
- **Context:** Refreshes, duplicate clicks and provider outages must not lose work or fabricate success.
- **Options considered:** LiveView-bound tasks or database-backed Oban jobs.
- **Choice:** Oban with account-scoped requests, idempotency keys and bounded retries.
- **Why:** Generation survives page navigation; PostgreSQL avoids an extra queue service. Adds migrations and explicit state transitions.
- **Agent's role:** Proposed durability boundaries and failure tests; participant emphasized real agent behavior and failure handling.
- **Commits:** `97e23b4`.
- **Looking back:** Real provider evaluation pending secure API configuration.

### D4. Authentication visual direction and motion
- **When:** Day 3, December 6 (verified from git).
- **Area:** Architecture and interface
- **Context:** Authentication visual direction and motion.
- **Options considered:** Reconstructed comparison (December 7): Keep generated authentication styling; use a distinct editorial layout with stable standard controls.
- **Choice:** use an ultramarine/citrus editorial auth layout with self-hosted DM Sans.
- **Why:** distinct identity while preserving standard, stable auth controls.
- **Agent's role:** Codex implemented and verified the change described in the original entry. No additional participant instruction is asserted for this entry.
- **Commits:** `97e23b4`.
- **Looking back:** December 7 retrospective: Keep standard controls and reduced-motion support; the initial palette was superseded by D6.

### D5. Profile confirmation and build-only AI
- **When:** Day 3, December 6 (verified from git).
- **Area:** Architecture and interface
- **Context:** live LLM integration comes last; DisabledProvider prevents network calls even if credentials exist.
- **Options considered:** Reconstructed comparison (December 7): Apply discovered skills immediately; persist an editable proposal and require confirmation. Enable the provider during construction; keep it disabled until authorized.
- **Choice:** persist account-owned skill profiles with optimistic versions and explicit confirmation; taxonomy remains read-only.
- **Why:** synonyms and custom skills must be reviewable, and stale tabs must not overwrite newer work.
- **Agent's role:** implement and test contexts, streamed request history, confirmation and failure fallback.
- **Commits:** `c09e8b9`.
- **Looking back:** December 7 retrospective: Keep explicit confirmation and optimistic versions. Discovery should propose skills, not establish proficiency.

### D6. Gamma color reference
- **When:** Day 3, December 6 (verified from git).
- **Area:** Architecture and interface
- **Context:** Gamma color reference.
- **Options considered:** Reconstructed comparison (December 7): Retain D4's ultramarine/citrus palette; adopt the participant's Gamma reference within the existing layout.
- **Choice:** user requested colors from https://gamma.app/. Sampled live CSS: navy #002253, action #0540ad, vivid blue #0740df, sky #63acf7, cream #faf9f5.
- **Why:** use the requested reference palette while preserving Gu!des layouts and accessible stationary controls.
- **Agent's role:** Codex implemented and verified the change described in the original entry. No additional participant instruction is asserted for this entry.
- **Commits:** `c09e8b9`.
- **Looking back:** December 7 retrospective: Centralize color tokens so a later palette change does not require rebuilding navigation.

### D7. Testable learning flow before live AI
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** Testable learning flow before live AI.
- **Options considered:** Reconstructed comparison (December 7): Wait for live generation before testing the journey; provide an explicitly opt-in authored preview.
- **Choice:** add an explicitly opt-in Elixir sample path and authored sample lessons, labelled preview throughout; no generated or personalized claims.
- **Why:** participant requests working roadmap, classroom and progress now with LLM disconnected. Production generation remains pending.
- **Agent's role:** Codex implemented and verified the change described in the original entry. No additional participant instruction is asserted for this entry.
- **Commits:** `59bcd9e`.
- **Looking back:** December 7 retrospective: Keep previews clearly labeled and separate from real personalized generation.

### D8. Saved classroom content and honest evidence
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** Saved classroom content and honest evidence.
- **Options considered:** Reconstructed comparison (December 7): Regenerate teaching on each visit; persist content against the step criteria. Mix all evidence into completion; store exercises, quiz attempts and self-reported completion separately.
- **Choice:** persist one sample lesson per step/criteria fingerprint; keep quiz keys server-side and score submitted choices deterministically.
- **Why:** saved content stays usable without AI; exercise storage, quiz results and self-reported completion are separate evidence types. Code is never executed.
- **Agent's role:** Codex implemented and verified the change described in the original entry. No additional participant instruction is asserted for this entry.
- **Commits:** `a2747d3`.
- **Looking back:** December 7 retrospective: Keep saved teaching usable during outages and preserve the distinction between practice and mastery.

### D9. Completion, revisions and display modes
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** Completion, revisions and display modes.
- **Options considered:** Reconstructed comparison (December 7): Overwrite completion when revising a path; append events and count completion against current criteria.
- **Choice:** completion/reopening append events; progress counts current step criteria only. Revisions are drafts until accepted, with stale-version rejection.
- **Why:** preserve evidence and explain denominator changes; avoid treating quiz results or page visits as mastery.
- **Agent's role:** Codex implemented the slice and a separate review agent checked code and captures. UI verdict: ship captured layouts; two functional findings fixed with regression coverage.
- **Commits:** `e11ee3d`.
- **Looking back:** December 7 retrospective: Keep immutable history and explicit revision acceptance; changing criteria must have visible progress consequences.

### D10. Preserve reading orientation across lesson navigation
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** Next/Previous lesson patched content but retained the old scroll position, hiding the new heading on mobile.
- **Options considered:** Reconstructed comparison (December 7): Preserve the previous scroll position on a lesson change; reset focus and scroll only when lesson identity changes.
- **Choice:** a lesson-identity hook moves focus and scroll only when the lesson changes; the existing Lenis owner handles an immediate jump, with native scrolling under reduced motion. Saving work does not reposition the page.
- **Why:** Recovered rationale (December 7): The new lesson heading was hidden by retained scroll. Identity-based focus fixes orientation without jumping after saves; it adds hook lifecycle responsibility.
- **Agent's role:** Codex implemented and verified the change described in the original entry. No additional participant instruction is asserted for this entry.
- **Commits:** `ed131d1`.
- **Looking back:** December 7 retrospective: Keep the identity-based trigger so ordinary saves never interrupt reading.

### D11. Local console isolation and conversation workspace
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** Board uses account-owned saved goal intent, skills, path and progress; it never fabricates AI goals or gaps. Profile panel switches retain unsaved edits; direct profile links open the editor.
- **Options considered:** Reconstructed comparison (December 7): Leave automatic development reload enabled despite reproduced frame errors; make browser reload opt-in while keeping server reload. Force every message to the bottom; follow only readers already near the bottom.
- **Choice:** no MutationObserver usage in the app bundle; script-free JSON/plain HTML controls were clean. Removing Phoenix's hidden browser-reload frame stopped new errors; restoring it reproduced the error. An early page error listener did not receive it, so the underlying browser/frame integration stack remains unidentified.
- **Why:** Recovered rationale (December 7): The reload-frame experiment isolated a development trigger without identifying its underlying cause. Opt-in browser reload avoids that trigger at the cost of automatic browser refresh.
- **Agent's role:** Codex implemented and verified the change described in the original entry. No additional participant instruction is asserted for this entry.
- **Commits:** `946cbcf`.
- **Looking back:** December 7 retrospective: Keep the diagnostic limit explicit: the frame correlation was reproduced, but the underlying integration error was not identified.

### D12. Saved goals, gap comparison and manual roadmap fallback
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** goal-selection and gap-analysis screens connected to roadmap, keeping AI disconnected and current visual design.
- **Options considered:** Reconstructed comparison (December 7): Wait for generated targets; let learners confirm requirements and build a labeled manual draft. Treat taxonomy parents as prerequisites; compare confirmed identities and levels only.
- **Choice:** store role/project/stack intent plus user-confirmed requirements. Match starter graph identities (or exact custom names) against confirmed profile levels. Distinguish missing, below-target, unconfirmed and covered-by-self-report; never claim mastery or infer taxonomy prerequisites.
- **Why:** Recovered rationale (December 7): Learners need a usable path while AI is disconnected. Confirmed requirements support honest deterministic comparison, but manual effort estimates are not validated curricula.
- **Agent's role:** Participant steering: goal-selection and gap-analysis screens connected to roadmap, keeping AI disconnected and current visual design.
- **Commits:** `005f527`.
- **Looking back:** December 7 retrospective: Keep the manual alternative and explicit unknown levels. A taxonomy hierarchy is not curriculum evidence.

### D13. Learning pace without progress penalties
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** implement the approved plan's study-time preference while live AI remains disconnected.
- **Options considered:** Reconstructed comparison (December 7): Use calendar deadlines and reset missed work; estimate sessions from saved pace without changing completion.
- **Choice:** account-owned minutes per session and study days per week, with version checks and database bounds. Start values are explicitly unsaved; concurrent tabs cannot silently overwrite preferences.
- **Why:** Recovered rationale (December 7): Pace should help plan effort without penalizing absence. Session estimates are simple and durable, but do not promise calendar finish dates.
- **Agent's role:** Codex implemented and verified the change described in the original entry. No additional participant instruction is asserted for this entry.
- **Commits:** `c5acbd9`.
- **Looking back:** December 7 retrospective: Keep missed days consequence-free. Estimates need concrete activities, which D48 later adds.

### D14. Progressive study setup and compact workspace navigation
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** softer text fields, rising step transitions, collapsible sidebar, gradients and a more spacious outline/content/companion classroom.
- **Options considered:** Reconstructed comparison (December 7): Show the pace form all at once; progressively reveal minutes, days and review while preserving inputs.
- **Choice:** progressively enhance the existing saved pace form into minutes → days → review. Validate each field before advancing; keep both inputs mounted, preserve Back values, and persist only on explicit Save. GSAP entrance has reduced-motion and teardown handling; existing Lenis remains the only scroll owner.
- **Why:** Recovered rationale (December 7): Progressive disclosure reduces the visible form while keeping Back and Save predictable. Mounted inputs preserve values but require careful LiveView replacement handling.
- **Agent's role:** Participant steering: softer text fields, rising step transitions, collapsible sidebar, gradients and a more spacious outline/content/companion classroom.
- **Commits:** `dbc551f`.
- **Looking back:** December 7 retrospective: Keep explicit Save and Back retention. Test replacement DOM nodes as well as the initial render.

### D15. Workspace resume and classroom orientation
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** continue Creatify/Udacity-inspired refinement with AI disconnected.
- **Options considered:** Reconstructed comparison (December 7): Resume from older profile intent; prioritize the saved goal and expose the next unfinished lesson.
- **Choice:** direct resume card on the learning board; saved goal takes precedence over older profile intent. Conversation width, composer and artifact styling follow the existing design.
- **Why:** Recovered rationale (December 7): The saved goal is more current than older profile intent. A direct resume action reduces navigation while preserving out-of-order exploration.
- **Agent's role:** Participant steering: continue Creatify/Udacity-inspired refinement with AI disconnected.
- **Commits:** `cf4542d`.
- **Looking back:** December 7 retrospective: Keep course position and resume visible; navigation should not imply completion.

### D16. Resume classroom work without overwriting drafts
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** Saved exercises can be copied into an empty editor. Restore looks up entries within the current account and lesson, rejects other entry kinds and refuses to overwrite nonempty drafts. Original evidence stays immutable.
- **Options considered:** Reconstructed comparison (December 7): Discard drafts when switching lessons; retain lesson-keyed drafts while the classroom remains open. Overwrite the editor on restore; restore only into an empty draft.
- **Choice:** lesson-keyed transient LiveView drafts for exercises/questions during classroom navigation. Explicit Save remains the persistence boundary; leaving or refreshing loses unsaved drafts and the exercise form states this.
- **Why:** Recovered rationale (December 7): Switching lessons should not erase current work or overwrite an editor. Transient drafts simplify navigation, but explicit saving remains necessary before leaving or refreshing.
- **Agent's role:** Codex implemented and verified the change described in the original entry. No additional participant instruction is asserted for this entry.
- **Commits:** `382b8a1`.
- **Looking back:** December 7 retrospective: Keep overwrite protection and clearly state that refresh loses unsaved drafts.

### D17. Softer controls and left navigation at every size
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** remove colored textbox borders, reduce heavy blue, retain a left sidebar instead of horizontal navigation.
- **Options considered:** Reconstructed comparison (December 7): Keep the horizontal mobile navigation and colored input borders; use an expandable left rail and quieter fields.
- **Choice:** borderless soft-shadow inputs, neutral focus shadows, slate-blue actions and pale selected surfaces. Mobile mounts a compact left rail; expansion overlays content instead of squeezing it.
- **Why:** Recovered rationale (December 7): The participant rejected heavy borders and horizontal mobile navigation. A left overlay keeps content width, at the cost of temporarily covering part of the lesson.
- **Agent's role:** Participant steering: remove colored textbox borders, reduce heavy blue, retain a left sidebar instead of horizontal navigation.
- **Commits:** `c778f96`.
- **Looking back:** December 7 retrospective: Keep navigation consistent across sizes, with visible keyboard focus and an overlay that does not squeeze content.

### D18. Find saved classroom work by type
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** refine saved evidence retrieval while provider-dependent features remain deferred under the user’s LLM-last instruction.
- **Options considered:** Reconstructed comparison (December 7): Show one mixed evidence history; add type filters scoped to the current account and lesson.
- **Choice:** All, Exercises, Questions and Activity filters within the existing companion. Reads stay account/lesson scoped; switching lessons resets the filter. All writes refresh the selected category without changing saved evidence or progress semantics.
- **Why:** Recovered rationale (December 7): A mixed history makes individual exercises and questions hard to find. Scoped filters improve retrieval without introducing new evidence types or writes.
- **Agent's role:** Recovered from the original entry: refine saved evidence retrieval while provider-dependent features remain deferred under the user’s LLM-last instruction.
- **Commits:** `a50cdfd`.
- **Looking back:** December 7 retrospective: Keep a single underlying history and filter reads without changing evidence or progress.

### D19. Review manual path changes without losing evidence
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** Progress history resolves readable lesson titles across versions. Changed criteria require fresh completion; unchanged criteria preserve it. Editor receives keyboard focus, fields retain borderless shadows.
- **Options considered:** Reconstructed comparison (December 7): Edit the accepted path in place; create a reviewed revision before acceptance.
- **Choice:** edit effort and completion criteria on manual roadmaps, then review a version before explicit acceptance. Keep server-owned keys/outcomes and optimistic revision checks; reject invalid estimates and stale tabs.
- **Why:** Recovered rationale (December 7): Changing criteria can invalidate completion. Reviewed versions preserve evidence and make the change explicit, at the cost of an additional acceptance step.
- **Agent's role:** Codex implemented and verified the change described in the original entry. No additional participant instruction is asserted for this entry.
- **Commits:** `e4b1f5c`.
- **Looking back:** December 7 retrospective: Keep criteria-based completion reuse and stale-version rejection. Changed requirements should not silently inherit completion.

### D20. Prepare release and real-mail configuration without enabling AI
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** Prepare release and real-mail configuration without enabling AI.
- **Options considered:** Reconstructed comparison (December 7): Leave release and email setup undocumented; prepare Phoenix release helpers and explicit runtime mail configuration. Silently capture production email; require production mail settings.
- **Choice:** Phoenix-generated release/migration helpers and environment-only Resend sender configuration. Production requires mail settings rather than silently capturing login mail; development/test adapters stay local. No provider account provisioned or mail sent.
- **Why:** Recovered rationale (December 7): Local builds need a repeatable deployment starting point and honest email behavior. Runtime configuration avoids embedded credentials but does not prove hosted delivery works.
- **Agent's role:** Codex implemented and verified the change described in the original entry. No additional participant instruction is asserted for this entry.
- **Commits:** `91003b4`.
- **Looking back:** December 7 retrospective: Keep local build evidence separate from deployment claims. Hosted delivery and mail still need environment-specific checks.

### D21. Make orientation consistent across the learning journey
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** Accepted roadmaps expose the next lesson and completed/current/upcoming states; draft revisions do not inherit active-path progress. Test failed before implementation, then 173 Elixir tests and 8 JS checks passed.
- **Options considered:** Reconstructed comparison (December 7): Retain separate navigation patterns on each page; share the menu and expose next actions consistently.
- **Choice:** shared grouped left menu, compact account disclosure and one header for display controls. Preserve classroom outline, panel draft behavior and established palette. Mobile expanded menu is bounded to the viewport.
- **Why:** Recovered rationale (December 7): Changing menus and buried next actions made orientation difficult. Shared navigation reduces inconsistency while keeping classroom-specific controls.
- **Agent's role:** Recovered from the original entry: overall design/menu still unsatisfactory. Review found changing navigation, duplicated header links and a buried next action.
- **Commits:** `6da07a4`.
- **Looking back:** December 7 retrospective: Keep draft revision progress separate from the active path and bound the mobile menu to the viewport.

### D22. Explicit OpenAI skill-discovery activation
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** User authorized connecting OpenAI. API credentials are not configured locally; subscription eligibility and key setup remain user-owned. No account identity or credential recorded.
- **Options considered:** Reconstructed comparison (December 7): Activate AI whenever a key is present; require explicit provider selection and key/model configuration.
- **Choice:** AI_PROVIDER=openai opt-in with required key/model; default remains disabled and tests ignore shell activation. Hidden-input terminal launcher stores no secret file and prevents a second server on the same port.
- **Why:** Recovered rationale (December 7): AI activation must be deliberate and tests must not spend money because of shell settings. Explicit configuration adds setup steps but isolates credentials and paid behavior.
- **Agent's role:** Codex implemented and verified the change described in the original entry. No additional participant instruction is asserted for this entry.
- **Commits:** `6891f91`.
- **Looking back:** December 7 retrospective: Keep tests isolated from shell activation and credentials out of files and logs.

### D23. Introduce the product before the workspace
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** User requested an Attio-inspired app preview, GSAP/Lenis landing page, signed-in welcome and sun/moon-only display controls. Built a public LiveView homepage with four explicitly illustrative tour screens and account-aware signup/return actions.
- **Options considered:** Reconstructed comparison (December 7): Send visitors straight into the workspace; introduce the product with an illustrative public tour.
- **Choice:** User requested an Attio-inspired app preview, GSAP/Lenis landing page, signed-in welcome and sun/moon-only display controls. Built a public LiveView homepage with four explicitly illustrative tour screens and account-aware signup/return actions.
- **Why:** Recovered rationale (December 7): Visitors need to understand the product before entering an account workflow. An illustrative tour explains it without pretending those screens are a learner's real results.
- **Agent's role:** Codex implemented and verified the change described in the original entry. No additional participant instruction is asserted for this entry.
- **Commits:** `2c6e546`.
- **Looking back:** December 7 retrospective: Keep illustrative screens labeled and account-aware calls to action based on actual saved state.

### D24. Richer workspace color roles
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** User requested purple, green and orange. Violet owns actions, aubergine owns navigation, citrus marks selected destinations, green marks progress and orange warms highlights. Keep readable lesson surfaces and borderless fields.
- **Options considered:** Reconstructed comparison (December 7): Retain the Gamma-derived palette; implement the participant's violet, green and orange direction through shared role-based tokens.
- **Choice:** User requested purple, green and orange. Violet owns actions, aubergine owns navigation, citrus marks selected destinations, green marks progress and orange warms highlights. Keep readable lesson surfaces and borderless fields.
- **Why:** Recovered rationale (December 7): Shared color roles implement the participant's direction consistently across themes and screens. Readable content surfaces limit how much decorative color is used.
- **Agent's role:** Codex implemented and verified the change described in the original entry. No additional participant instruction is asserted for this entry.
- **Commits:** `2b19310`.
- **Looking back:** December 7 retrospective: Keep green for progress and readable lesson surfaces; avoid spreading decorative color into every control.

### D25. Keep quality evidence tied to the five capabilities
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** User prioritizes offline testing before spending API credits. Added a release checklist mapping existing tests to demo gates, WCAG 2.2 AA and OWASP ASVS references, and a three-minute rehearsal sequence.
- **Options considered:** Reconstructed comparison (December 7): Start paid API testing immediately; verify offline capability gates first.
- **Choice:** User prioritizes offline testing before spending API credits. Added a release checklist mapping existing tests to demo gates, WCAG 2.2 AA and OWASP ASVS references, and a three-minute rehearsal sequence.
- **Why:** Recovered rationale (December 7): Offline checks catch workflow failures before spending the limited API budget. They cannot establish real-provider quality or replace a complete manual standards audit.
- **Agent's role:** Codex implemented and verified the change described in the original entry. No additional participant instruction is asserted for this entry.
- **Commits:** `7f07ce7`.
- **Looking back:** December 7 retrospective: Keep automated results tied to specific checks. Passing tests does not certify accessibility or security compliance.

### D26. Guided entry before the learning workspace
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** User testing exposed a misleading tour CTA, crowded navigation and inconsistent auth. Researched staged questions, progressive disclosure, answer review and modal accessibility; recorded the revised journey in docs/product/guided-journey.md.
- **Options considered:** Reconstructed comparison (December 7): Keep a crowded workspace as onboarding; use resumable staged questions followed by review and path choice.
- **Choice:** Use resumable, staged skills and goal questions before opening the learning workspace; record the design before implementation.
- **Why:** Recovered rationale (December 7): The existing entry exposed too many controls and inconsistent actions. Staged questions make review manageable while requiring durable drafts for interruptions.
- **Agent's role:** Codex implemented and verified the change described in the original entry. No additional participant instruction is asserted for this entry.
- **Commits:** `d7a5cb3`.
- **Looking back:** December 7 retrospective: Keep the draft durable and make the transition into the classroom explicit.

### D27. Implement the focused offline journey
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** Added authenticated, durable skills/goal/rhythm questions, review, local practice path and explicit acceptance into classroom. Three main nav items replace the crowded menu; login uses branded SVG motion and a single password form with email recovery.
- **Options considered:** Reconstructed comparison (December 7): Retain the multi-panel entry flow; implement focused skills, goal and rhythm questions with explicit acceptance.
- **Choice:** Persist guided setup with review and explicit path acceptance. Keep target selection manual while the LLM is disconnected.
- **Why:** Recovered rationale (December 7): The planned journey needed an actual offline acceptance flow. Manual targets made it testable before AI, but could not be presented as generated recommendations.
- **Agent's role:** Codex implemented and verified the change described in the original entry. No additional participant instruction is asserted for this entry.
- **Commits:** `b9f65f8` (original implementation omitted its trailer; see audit below).
- **Looking back:** December 7 retrospective: Keep optimistic checks around settings and path transactions. Navigation simplification does not remove concurrency risks.

### D28. Fresh learner entry and bounded API testing
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** Reset only the synthetic learner’s learning records at their request; preserved login and created separate QA credentials outside the repo. Default login now resumes /continue, which sends fresh users to /start.
- **Options considered:** Reconstructed comparison (December 7): Reuse the learner account for QA and allow uncapped calls; isolate QA and reserve a shared bounded budget before requests.
- **Choice:** Resume fresh learners in setup and reserve five cents atomically per model attempt within a persistent shared five-dollar test cap.
- **Why:** Recovered rationale (December 7): QA should not contaminate learner evidence or overspend. Atomic reservations fail closed; uncertain calls consume their reservation rather than risking an understated total.
- **Agent's role:** Codex implemented and verified the change described in the original entry. No additional participant instruction is asserted for this entry.
- **Commits:** `55860b6`.
- **Looking back:** December 7 retrospective: Keep the budget independent of account resets and fail closed when it is exhausted.

### D29. Repair API launcher before key entry
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** Single-quote the literal $5 notice so strict Bash does not expand a missing positional argument. A PTY regression test reproduces the failure then verifies startup with mock executables, no network and no exposed credentials.
- **Options considered:** Reconstructed comparison (December 7): Keep the double-quoted shell notice that expands $5; single-quote the literal notice and exercise the launcher in a PTY.
- **Choice:** Quote the literal budget notice so the strict-shell launcher does not expand it as a positional parameter.
- **Why:** Recovered rationale (December 7): Strict Bash treated the literal budget notice as an unset positional argument. Quoting fixes startup; a mocked PTY test checks the failure without exposing a real key.
- **Agent's role:** Codex implemented and verified the change described in the original entry. No additional participant instruction is asserted for this entry.
- **Commits:** `6259c9c`.
- **Looking back:** December 7 retrospective: Keep launcher checks independent of real credentials and network calls.

### D30. Verify the live connection without contaminating learner data
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** One live skill-discovery request from a separate QA account succeeded on its first attempt, persisted across reload and reserved $0.05 of the $5 allowance. No further paid request was sent.
- **Options considered:** Reconstructed comparison (December 7): Test live extraction in the learner's active account; use a separate QA account and verify persistence there.
- **Choice:** Run one live discovery request in a separate QA account, preserving the learner account and recording observed failure modes.
- **Why:** Recovered rationale (December 7): A separate account proves real transport and persistence without modifying learner data. One successful request is a bounded smoke test, not a general quality guarantee.
- **Agent's role:** Codex implemented and verified the change described in the original entry. No additional participant instruction is asserted for this entry.
- **Commits:** `ce1aa7b`.
- **Looking back:** December 7 retrospective: Keep paid checks deliberate and report unresolved output quality even when transport succeeds.

### D31. Connect reviewed AI planning and saved lessons
- **When:** Day 3, December 6 (verified from git).
- **Area:** Learning workflow
- **Context:** Connect reviewed AI planning and saved lessons.
- **Options considered:** Reconstructed comparison (December 7): Use offline practice briefs only; add validated generated proposals and saved lessons with explicit acceptance.
- **Choice:** Generate reviewed roadmap proposals and persisted lessons through the real provider, with validation, account scoping and server-side quiz grading.
- **Why:** Recovered rationale (December 7): The agent must do real planning and teaching while learners retain approval. Schema checks, cache versions and stored lessons add complexity but avoid treating arbitrary responses as trusted state.
- **Agent's role:** Codex implemented and verified the change described in the original entry. No additional participant instruction is asserted for this entry.
- **Commits:** `ea0ef3c`.
- **Looking back:** December 7 retrospective: Keep discovery separate from aspirations, version caches and validate every operation's output independently.

### D32. Conversational setup and local CV reading
- **When:** Day 4, December 7 (verified from git).
- **Area:** Learning workflow
- **Context:** Conversational setup and local CV reading.
- **Options considered:** Reconstructed comparison (December 7): Require manual experience entry only; add browser-side PDF/TXT reading with excerpt review before AI extraction.
- **Choice:** Use conversational single-question setup and read PDF/TXT CV content locally before reviewed extraction.
- **Why:** Recovered rationale (December 7): CV import reduces repetitive typing. Local extraction avoids uploading the source file, but extracted text still requires review before sending it to the AI service.
- **Agent's role:** Recovered summary (December 7): The participant requested a conversational setup and CV input. Codex implemented local PDF/TXT reading and checked the mobile review and save flow.
- **Commits:** `bda3713`.
- **Looking back:** December 7 retrospective: Keep source documents local and make extracted text reviewable. This initial interaction was simplified in D33.

### D33. Extract CV skills directly; make corrections free and visible
- **When:** Day 4, December 7 (verified from git).
- **Area:** Learning workflow
- **Context:** Extract CV skills directly; make corrections free and visible.
- **Options considered:** Reconstructed comparison (December 7): Keep raw-CV copying and truncation; extract skills directly into editable chips with redaction and bounds.
- **Choice:** Extract skills directly from bounded CV content, keeping proposed skills editable and reviewable.
- **Why:** Recovered rationale (December 7): Raw text copying and truncation made CV intake cumbersome. Editable skill chips expose corrections, while bounds and redaction reduce unnecessary personal data sent to the provider.
- **Agent's role:** Recovered summary (December 7): Codex replaced cumbersome raw-text intake with editable proposals and tested long synthetic CVs. Corrections remain explicit learner actions without extra model calls.
- **Commits:** `360dee9`.
- **Looking back:** December 7 retrospective: Keep manual corrections free of model calls and contact filtering before logged server events.

### D34. One coordinated GSAP and Lenis motion system
- **When:** Day 4, December 7 (verified from git).
- **Area:** Learning workflow
- **Context:** User asked for authored experience beyond literal suggestions. Use one GSAP-driven Lenis owner for journey navigation, directional question timelines, bounded choice staggers, Flip chip reflow and chapter-based map progress. Preserve native touch/nested controls and reduced motion; no extra LLM calls.
- **Options considered:** Reconstructed comparison (December 7): Add separate scrolling/animation owners per component; coordinate motion through one GSAP-driven Lenis lifecycle.
- **Choice:** Coordinate guided setup animation through the existing GSAP/Lenis lifecycle rather than adding another scroll owner.
- **Why:** Recovered rationale (December 7): Competing scroll owners and replayed animation can disrupt navigation. One lifecycle coordinates movement, with additional cleanup and reduced-motion testing obligations.
- **Agent's role:** Recovered summary (December 7): The participant asked for a more authored interaction. Codex coordinated question, chip and scroll motion and verified reduced-motion behavior.
- **Commits:** `610be16`.
- **Looking back:** December 7 retrospective: Keep reduced motion, native touch and nested controls first-class; test cleanup and owner reuse.

### D35. Align discovery contracts and propose supported foundations
- **When:** Day 4, December 7 (verified from git).
- **Area:** Learning workflow
- **Context:** Align discovery contracts and propose supported foundations.
- **Options considered:** Reconstructed comparison (December 7): Extract only explicitly named skills; propose closely supported foundations with visible inference labels and unknown proficiency. Keep mismatched schema bounds; align output schema and validator.
- **Choice:** Correct CV extraction contracts and infer supporting skills as reviewable proposals rather than confirmed proficiency.
- **Why:** Recovered rationale (December 7): The provider schema and validator disagreed, and useful foundations could be implicit in project descriptions. Aligned bounds and labeled inference improve discovery while keeping proficiency unconfirmed.
- **Agent's role:** Recovered summary (December 7): Codex reproduced the schema mismatch after a failed CV request, aligned the contract and tested labeled inferred foundations without assigning proficiency.
- **Commits:** `2687292`.
- **Looking back:** December 7 retrospective: Keep inference reviewable. A plausible skill suggestion must never become an assumed proficiency level.

### D36. Visible journey back navigation
- **When:** Day 4, December 7 (verified from git).
- **Area:** Learning workflow
- **Context:** Add a sticky header arrow for skill review, pending/failed extraction and later questions; initial input has Home. Back preserves typed skills and makes no paid request. LiveView regressions reproduced before fix.
- **Options considered:** Reconstructed comparison (December 7): Leave Back hidden during pending or failed requests; provide stable navigation that preserves input without another paid call.
- **Choice:** Keep the header back arrow available while discovery is pending or failed, without making extra AI calls.
- **Why:** Recovered rationale (December 7): A learner must be able to recover from a stalled request without paying again or losing input. A stable Back control adds state handling but avoids trapping the user.
- **Agent's role:** Recovered summary (December 7): Codex added recovery navigation, reproduced missing Back controls in tests and fixed obsolete discovery cache selection.
- **Commits:** `840f547`.
- **Looking back:** December 7 retrospective: Keep recovery navigation available during failures and exclude obsolete prompt results from cache lookup.

### D37. Goal-led AI planning and stable saving feedback
- **When:** Day 4, December 7 (verified from git).
- **Area:** Learning workflow
- **Context:** Goal submission automatically requests a proposal; review leads to study time and a saved roadmap. Back reuses reviewed focus; goal changes clear obsolete targets. Manual target entry remains for disconnected mode.
- **Options considered:** Reconstructed comparison (December 7): Require a separate proposal request after goal entry; request it on goal submission and review before pace. Reuse targets after goal edits; invalidate them.
- **Choice:** Let AI propose learning requirements from the stated goal before the learner chooses pace and accepts a path.
- **Why:** Recovered rationale (December 7): A submitted goal should lead directly to a reviewable proposal. Invalidation prevents obsolete targets surviving goal edits, while reuse avoids unnecessary repeated calls.
- **Agent's role:** Recovered summary (December 7): Codex connected goal submission to proposal review and verified a real proposal, pace selection and roadmap in the QA account.
- **Commits:** `372b3d5`.
- **Looking back:** December 7 retrospective: Keep accepted targets tied to the goal that generated them and persist clear saving states.

### D38. Connected gaps, honest progress and curated video resources
- **When:** Day 4, December 7 (verified from git).
- **Area:** Learning workflow
- **Context:** Add GSAP milestone routes to proposed focus, accepted roadmap and classroom, with visible gap labels, current/done/upcoming states and a destination flag. Completion criteria use green check icons without claiming completion. Guidance is smaller and italic.
- **Options considered:** Reconstructed comparison (December 7): Fabricate placeholder video matches; show publisher-verified resources only when a curated match exists. Replay routes on every save; animate meaningful state changes only.
- **Choice:** Add connected gap timelines and curated optional videos with explicit provenance, completion states and reduced-motion support.
- **Why:** Recovered rationale (December 7): Supplementary resources must be real and their provenance clear. Curated matches are limited in coverage, but avoid fabricated links and additional discovery calls.
- **Agent's role:** Recovered summary (December 7): The participant asked for clearer routes and useful resources. Codex added state-aware maps and verified curated publisher links without fabricating matches.
- **Commits:** `8334d63`.
- **Looking back:** December 7 retrospective: Keep video duration separate from practice time and do not make supplementary resources look generated or required.

### D39. Visible comparison and portable progress
- **When:** Day 4, December 7 (verified from git).
- **Area:** Learning workflow
- **Context:** Bring current versus required levels, gap status and starter-graph provenance into journey and matching roadmap. Scope comparisons to the goal that produced the path; keep custom skills explicit and unknown proficiency unconfirmed. No learner data changes.
- **Options considered:** Reconstructed comparison (December 7): Show only a list of gaps; expose current versus required levels and provenance. Export raw saved answers; export a bounded progress summary.
- **Choice:** Show current/required skill comparisons and provide a pace-based next session plus an export that excludes raw answers.
- **Why:** Recovered rationale (December 7): A gap list alone hides why a step is needed. Explicit level comparison and a bounded export improve understanding without exposing raw exercises or implying verified mastery.
- **Agent's role:** Recovered summary (December 7): Codex made the comparison and report explicit, tested account isolation and checked desktop/mobile rendering and clipboard recovery.
- **Commits:** `10fe5e9`.
- **Looking back:** December 7 retrospective: Keep comparison scoped to the path's goal and unknown levels explicit; exported progress is not proof of mastery.

### D40. Contain provider exceptions and document idiomatic Elixir choices
- **When:** Day 4, December 7 (verified from git).
- **Area:** Learning workflow
- **Context:** Participant shared organizer guidance emphasizing idiomatic core code, agent steering and graceful AI failure. They also relayed removal of the work-log line cap.
- **Options considered:** Rescue the entire Oban job, depend only on job retries, or contain unexpected adapter failures at the provider call.
- **Choice:** Narrow provider-call rescue and result-shape checks return a terminal provider_error. Keep database errors and process supervision visible to Oban. Existing transient response retries remain bounded.
- **Why:** A failed external call must not block future learner requests or expose raw provider details. Broad rescue would conceal database and implementation failures.
- **Agent's role:** Inspected supervision and context boundaries, wrote a failing reproduction, applied the narrow fix and verified new requests are allowed afterward. Participant supplied the judging emphasis and prioritized reliability over more decorative features.
- **Commits:** `ddc4d41`.
- **Looking back:** 214 Elixir tests and asset build pass. No learner account writes, live API calls or deliberate production failures. The release includes a focused review document and a three-minute recording checklist; live recording remains pending.

### D41. Make completed timeline stages visible
- **When:** Day 4, December 7 (verified from git).
- **Area:** Learning workflow
- **Context:** Participant identified empty foundation and earlier-stage circles during acceptance testing and supplied a Proxify reference.
- **Options considered:** Reconstructed comparison (December 7): Leave earlier timeline nodes empty; check passed setup chapters and confirmed foundations, while deriving lesson checks from recorded completion.
- **Choice:** Derive setup checks from passed chapters and lesson checks from recorded completion; clear them when returning or reopening.
- **Why:** Recovered rationale (December 7): Empty earlier nodes obscured progress. Deriving checks from setup stage or recorded lesson completion makes forward and reverse transitions consistent without conflating navigation with learning.
- **Agent's role:** Recovered summary (December 7): The participant supplied a timeline reference and requested checks on passed stages. Codex implemented reversible setup checks and completion-based lesson checks.
- **Commits:** `afe10ca`.
- **Looking back:** December 7 retrospective: Keep Back and reopening reversible; passing a page is not completing a lesson.

### D42. Resolve catalogue identities before validating AI plans
- **When:** Day 4, December 7 (verified from git).
- **Area:** Learning workflow
- **Context:** A CV-derived platform profile and AI engineering goal repeatedly failed gap analysis. Three existing requests each failed after two attempts in about 24 seconds.
- **Options considered:** Reconstructed comparison (December 7): Reject every name/ID mismatch; canonicalize a known catalogue ID before validating the plan.
- **Choice:** Initially canonicalize generated labels from valid catalogue IDs. D50 later narrows this rule after a live semantic mismatch.
- **Why:** Recovered rationale (December 7): A reproduced catalogue label mismatch rejected an otherwise useful response. Canonicalization reduced redundant-data failures, but D50 later corrected the risk of trusting the ID over the intended topic.
- **Agent's role:** Recovered summary (December 7): The participant reported repeated failures for the Microsoft/SPFx profile and AI deployment goal. Codex reproduced the catalogue mismatch, tightened validation and verified the unchanged scenario on a live retry.
- **Commits:** `3b9000d`.
- **Looking back:** December 7 retrospective: D50 supersedes ID-only authority because a valid ID can still point to the wrong topic. Preserve semantic identity, not just schema validity.

### D43. Clarify classroom results, final steps and sidebar hierarchy
- **When:** Day 4, December 7 (verified from git).
- **Area:** Learning workflow
- **Context:** Participant found quiz results detached from unselected-looking answers and final-lesson navigation confusing. Added tests reproducing missing selected-state feedback and missing end-of-path guidance.
- **Options considered:** Reconstructed comparison (December 7): Show detached quiz feedback below the form; preserve selected answers and attach colored verdicts and explanations to each question.
- **Choice:** Restore selected quiz answers with inline verdicts, clarify final-step navigation, and reduce sidebar goal typography.
- **Why:** Recovered rationale (December 7): Detached verdicts and a final View progress button left learners unsure what happened or what to do. Inline feedback and completion guidance clarify state without making a passed quiz equal completion.
- **Agent's role:** Recovered summary (December 7): The participant requested inline red/green verdicts, clearer final-step navigation and smaller sidebar text. Codex added selected-state feedback and checked rendering against saved attempts.
- **Commits:** `c42f51a`.
- **Looking back:** December 7 retrospective: Keep correctness conveyed by text and icons as well as color. Explicit completion remains separate from quiz results.

### D44. Keep overall familiarity separate from individual proficiency
- **When:** Day 4, December 7 (verified from git).
- **Area:** Learning workflow
- **Context:** Investigated an unexpectedly short one-lesson path. The AI proposed RAG, MS 365 and AI Engineering, but setup assigned the overall intermediate answer to all 20 CV skills. The deterministic gap calculation then correctly excluded two incorrectly rated skills.
- **Options considered:** Reconstructed comparison (December 7): Apply overall familiarity to every extracted skill; retain unknown per-skill proficiency until individually confirmed.
- **Choice:** Keep each skill level unknown unless individually assessed; overall familiarity and AI tool usage cannot establish implementation proficiency.
- **Why:** Recovered rationale (December 7): One overall familiarity answer incorrectly rated every CV skill and removed needed lessons. Unknown individual levels preserve uncertainty, at the cost of later confirmation.
- **Agent's role:** Recovered summary (December 7): The participant challenged the single-lesson result and the assumption that using AI tools implies deployment skill. Codex traced the blanket proficiency assignment, fixed it and ran a live multi-lesson QA flow.
- **Commits:** `943266e`.
- **Looking back:** December 7 retrospective: Keep AI tool usage separate from implementing and deploying systems. This was the cause of the misleading one-lesson path.

### D45. Reduce goal typography and clarify learning-page copy
- **When:** Day 4, December 7 (verified from git).
- **Area:** Learning workflow
- **Context:** Replaced the full learner goal as the roadmap heading with Your learning path. Preserved the full text below it at regular 16px desktop / 14px mobile, bounded reading width and safe wrapping. Applied the same goal treatment to progress, goals and setup review; page headings now top out at 32px in the shared path header.
- **Options considered:** Reconstructed comparison (December 7): Render the full goal as a large heading; use a short heading and readable goal paragraph. Render all ready AI results as discovery; filter the stream by operation.
- **Choice:** Use a short roadmap heading and readable goal paragraph; limit conversation request rendering to skill discovery to prevent workspace crashes.
- **Why:** Recovered rationale (December 7): Long goals overwhelmed headings, and mixed operation results crashed the conversation view. Smaller goal text and operation-specific rendering improve readability and resilience without deleting saved history.
- **Agent's role:** Recovered summary (December 7): The participant requested smaller roadmap text and direct wording across pages. Codex reviewed the layouts and also reproduced and fixed the mixed-operation workspace crash.
- **Commits:** `5cff49c`.
- **Looking back:** December 7 retrospective: Keep long user content out of display headings and test mixed saved operation types in the workspace.

### D46. Verify typed learning and provide a planning-outage alternative
- **When:** Day 4, December 7 (verified from git).
- **Area:** Learning workflow
- **Context:** Participant asked for a real LLM typed-input test and useful recovery when AI is unavailable. Used an isolated QA account; preserved the participant's accepted path and work.
- **Options considered:** Reconstructed comparison (December 7): Prefer three requirements regardless of scope; cover requested outcomes with appropriate foundations. Offer only retry after failure; also offer a labeled manual path.
- **Choice:** Remove the preference for three AI requirements and add optional manual continuation after planning failure, preserving saved answers and existing lessons.
- **Why:** Recovered rationale (December 7): A preference for three requirements omitted requested deployment work, and retry-only failure handling blocked progress. Scope-led generation and a manual alternative retain useful work, but manual paths do not claim AI analysis.
- **Agent's role:** Recovered summary (December 7): The participant requested typed-input testing with the real LLM and useful outage recovery. Codex tested in an isolated account, removed the three-requirement preference and added a labeled manual continuation.
- **Commits:** `82a5fa5`.
- **Looking back:** December 7 retrospective: Keep arbitrary goals supported rather than hard-coding RAG. Manual fallback must never claim a completed AI analysis.

### D47. Preserve history and disclose work-log gaps
- **When:** Day 4, December 7, during the participant's work-log review.
- **Area:** Documentation and traceability.
- **Context:** The participant restated the required template and commit-link rules. An audit found incomplete fields and malformed or missing historical trailers.
- **Options considered:** Rewrite old commit messages; add verified references and disclose exceptions in a new commit.
- **Choice:** Preserve history, add existing commit hashes and missing dates, and document the exceptions explicitly.
- **Why:** The brief prohibits history rewriting. A later reference improves navigation but cannot retroactively satisfy an omitted trailer. Reconstructed comparisons are now labeled separately from contemporaneous deliberation.
- **Agent's role:** The participant challenged adherence to the supplied process. Codex inspected the log and commit bodies, acknowledged omissions and added verifiable references without claiming full compliance.
- **Commits:** `ed4fbc0`, `b92669b`.
- **Looking back:** Use the full template and validate trailers before every implementing commit. Audit should have happened earlier.

### D48. Generate transferable explanations and bounded practice activities
- **When:** Day 4, December 7, before implementation.
- **Area:** Learning content and agent validation.
- **Context:** The participant asked for cross-skill explanations and actual short activities instead of dividing total lesson time into estimates.
- **Options considered:** Maintain static analogy/activity templates; ask for free-form prose; generate structured content validated by Elixir.
- **Choice:** Generate evidence-linked transfer explanations and timed actions as part of each new lesson. Validate references against supplied profile names and durations against saved session minutes.
- **Why:** Supports arbitrary goals without imposing AI/RAG topics. Structured checks prevent invented source skills and over-budget activities; semantic teaching quality still requires review. Existing saved lessons are preserved.
- **Agent's role:** Participant selected the two extensions. Codex reviewed the starter kit and proposed integrating them into existing lessons rather than adding another workflow or automatic completion.
- **Commits:** `d319bea`, `db111a5`.
- **Looking back:** Live non-RAG testing generated source-skill connections and a 5+7+5+3-minute activity. Saved notes survived reload without completion. Generated code/prose still need review; prompts were tightened after spotting incomplete syntax and repetitive resume guidance. 226 Elixir tests and assets passed.
### D49. Check the starter contract and enforce log structure
- **When:** Day 4, December 7, before adding the documentation check.
- **Area:** Submission verification and development tooling.
- **Context:** The participant requested a starter-kit audit and compliance with the complete work-log template.
- **Options considered:** Leave narrative entries and rely on manual reminders; normalize explicit fields and add a repeatable checker; rewrite historical commits.
- **Choice:** Normalize fields, preserve disclosed historical omissions, and check decision order, required fields, commit references and exact new trailers. Do not rewrite history.
- **Why:** A repeatable check catches new omissions. Recovered comparisons improve the current document; missing contemporaneous fields and original trailer errors remain disclosed historical limitations.
- **Agent's role:** Participant required the audit. Codex compared the cloned README, stack tiers, work-log template and unchanged taxonomy with the application, then recorded implementation and submission gaps separately.
- **Commits:** `d319bea`, `db111a5`, `b92669b`.
- **Looking back:** The log now follows the field structure, but historical entries without recorded alternatives are not claimed substantively compliant. Add this check at project start next time.

### D50. Preserve custom skills when generated catalogue identities disagree
- **When:** Day 4, December 7, during live verification before this fix.
- **Area:** Gap analysis validation.
- **Context:** A real Elixir/Phoenix goal produced Elixir criteria paired with Golang's catalogue ID. Elixir is absent from the supplied graph; blindly trusting IDs mislabeled the step.
- **Options considered:** Always trust valid IDs; reject every name mismatch; resolve exact names and explicit aliases, preserving unmatched names as custom skills.
- **Choice:** Reject nonexistent IDs, prefer exact catalogue names, resolve explicit known aliases, and remove unrelated valid IDs from custom names.
- **Why:** Keeps the requested subject without silently inventing taxonomy equivalence. Custom skills remain visibly distinct. This refines D42's overly broad ID-authoritative rule.
- **Agent's role:** Codex caught the mismatch in a live non-RAG scenario requested by the participant and added a regression before correcting resolution.
- **Commits:** `d319bea`, `db111a5`.
- **Looking back:** Referential validity alone does not establish semantic identity. The new rule preserves the generated topic while still validating graph references.

### D51. Align CV upload limits and acknowledge rejected imports

- **When:** day 4
- **Area:** input validation and failure feedback
- **Context:** Recording rehearsal rejected an ordinary four-page PDF because its extracted text exceeded the server's 16 KB limit while the browser allowed 100 KB. The pending message remained after rejection.
- **Options considered:** Keep the smaller limit and require shortened CVs; truncate documents and risk losing later skills; accept the complete bounded extraction consistently.
- **Choice:** Allow up to 100 KB for CV draft text and skill discovery, retain 20 KB for other AI operations, and return an explicit import acknowledgement to the browser.
- **Why:** Preserve later experience sections within the existing browser bound. Larger CVs cost more input tokens; request budgeting and document limits still apply.
- **Agent's role:** The participant requested a real CV rehearsal and clean screen recording. The agent reproduced both failures before changing validation and status handling. The private CV remains outside git and public footage.
- **Commits:** `935f367`, `a32c7db`, `9b1ccfb`.
- **Looking back:** Aligning boundary limits is preferable to silent truncation. Regression tests use synthetic text, not the participant's CV.

### D52. Separate skill identity from level comparison

- **When:** day 4
- **Area:** interface
- **Context:** The participant identified cramped, uneven Current and Required labels in the gap review. Long skill names and status badges competed for the same row.
- **Options considered:** Shrink the existing three-column row; place level comparisons in a full-width row with equal columns and separate status badges.
- **Choice:** Use equal current/required cells, distinct tinted labels, and a separate skill/status row that stacks on small screens.
- **Why:** Preserve readable values and consistent alignment without making skill names smaller. The trade-off is slightly taller cards.
- **Agent's role:** The participant flagged the issue during recording. Codex adjusted the shared comparison component and checked responsive rendering.
- **Commits:** `a32c7db`, `9b1ccfb`.
- **Looking back:** Comparison values deserve their own space, especially for long catalogue names.


### D53. Separate starting a path from resuming accepted learning

- **When:** day 4
- **Area:** navigation and demo workflow
- **Context:** Signing in changed the landing button to Continue my learning even when the account had no path. This made the first-run journey misleading.
- **Options considered:** Change the hero label only when a path exists; keep a consistent build action and place resume in the account menu.
- **Choice:** Keep Build my learning path on the landing page, route it to setup, and show Continue my learning in the account menu only for an owned, selected, accepted path.
- **Why:** Account authentication is not evidence that learning has started. Resume remains available without replacing the main starting action. A scoped existence query adds a small header-render cost.
- **Agent's role:** The participant rejected the confusing recording and specified the desired landing-to-skills flow. Codex added failing navigation tests before implementing the change and is recording the real flow again.
- **Commits:** `544ca90`, `b632d92`.
- **Looking back:** A consistent primary action and a conditional resume action make first-time and returning states explicit.

### D54. Keep autosave feedback independent of page patches

- **When:** day 4
- **Area:** interface reliability and documentation
- **Context:** The participant saw the saved footer flicker in the real demo. Browser sampling showed LiveView removing the saving class within about 20 milliseconds during input updates. The README also mixed current features with old AI-disabled milestones.
- **Options considered:** Reapply the panel class after every patch; isolate a status hook and use explicit persistence acknowledgements. For documentation, retain chronological notes inline or separate current capabilities from history.
- **Choice:** An ignored, accessible status element owns its spinner and text. The server acknowledges persisted field values; newer dirty text cannot be marked saved by an older reply. Brief typing pauses stay in one saving state. The README lists all five capabilities, extensions and limitations, with historical notes in a separate file.
- **Why:** Stable feedback must reflect actual persistence without blinking on every patch. A short settling interval trades immediate confirmation for readability. Current documentation should not contradict enabled live AI behavior.
- **Agent's role:** The participant identified the visual bug and emphasized an LLM doing real work. Codex reproduced the flicker, wrote a failing persistence-event test, and separated real model operations from manual progress, saved questions and curated media in the README.
- **Commits:** `4d703a7`, `facee87`.
- **Looking back:** Save feedback belongs to the persistence lifecycle, not the question animation lifecycle. Keep explicit errors and reduced-motion support as the interface evolves.

### D55. Show CV import and revision consequences within the submission demo

- **When:** day 4
- **Area:** submission evidence and release
- **Context:** The participant requested CV upload and path revision in the final demo, labels for all five core capabilities, and the submission code on main. The video must remain under three minutes and be reviewed before upload.
- **Options considered:** Add scenes to the existing cut and exceed the limit; accelerate playback; rewrite the narration and replace redundant footage while preserving normal playback.
- **Choice:** A 2:55 Remotion edit with simple capability headings, a separate CV example, and a real revision that reopens a completed step while preserving history. Keep the missing-key test explicit. Fast-forward main to retain implementation history.
- **Why:** The evidence covers both extensions and failure behavior without claiming unseen functionality. Shortening repeated scenes preserves readable interactions, though the video cannot show every setting. Full HD export uses existing 900p captures, not a claimed native 4K recording.
- **Agent's role:** The participant insisted on smooth pacing, visible core capabilities, CV and revision evidence, and review before publication. Codex recorded the new interactions, tested the revision outcome, regenerated the narration and prepared the release checks and coverage table, and corrected the README CV text limit to match the existing 100 KB implementation.
- **Commits:** `87bd13e`, `e379a2e`, `d79553b`, `a70d8e4`.
- **Looking back:** Keep the review gate and truthful test disclosures. With more time, capture native 1080p source footage and provide a separate longer tutorial rather than overloading the submission video.

### D56. Run the submission checks on GitHub

- **When:** day 4
- **Area:** testing and delivery
- **Context:** The participant asked whether tests were included and requested a final code review before submission. Tests existed locally, but the public repository had no automated checks on pushes or pull requests.
- **Options considered:** Rely on recorded local test results; add a read-only GitHub Actions workflow with an isolated PostgreSQL service; add a broader deployment pipeline.
- **Choice:** Run compilation, non-mutating formatting checks, Elixir tests, browser-hook tests, asset builds, launcher tests and decision-log validation on GitHub. Fetch full history and check the actual PR head for decision trails. Keep live OpenAI calls outside CI.
- **Why:** Judges and contributors can inspect repeatable checks without an API key or access to the local machine. A single supported runtime keeps execution modest; cross-version and production deployment testing remain separate work.
- **Agent's role:** The participant requested concrete improvements before submitting. Codex reviewed the AI boundary and test setup, identified the missing CI workflow, clarified unit versus integration evidence and the distinct CV intake/provider bounds, updated the completed demo status without exposing its unlisted URL, and preserved the demonstrated product behavior.
- **Commits:** `1fe0503`, `248db11`.
- **Looking back:** Automating existing checks is a safer final change than restructuring large LiveViews immediately before submission. Add a runtime matrix and broader operational tests after the hackathon.

### D57. Publish selected native session evidence without private context

- **When:** day 4
- **Area:** submission evidence and privacy
- **Context:** The final checklist still marked native agent logs as pending, although configuration and decision history were present. The participant requested a completeness check before submission.
- **Options considered:** Publish raw session logs; publish only retrospective notes; export a reviewed selection of actual participant messages and visible agent replies.
- **Choice:** Publish selected native technical responses with UTC timestamps and an explicit selection disclaimer. Exclude casual user messages, private paths, identifiers, CV content, tool output and internal reasoning. Keep product direction summarized in the decision entries.
- **Why:** Technical excerpts retain native evidence without turning the submission into a chat transcript. The selection offers less context than a full session; the work log and commits explain decisions and outcomes.
- **Agent's role:** The participant requested submission evidence, then rejected casual conversation excerpts. Codex narrowed the export to technical agent responses and kept decision summaries and historical omissions separate.
- **Commits:** `1a6142e`, `3dc27d4`, `b8b8b58`.
- **Looking back:** The initial selection included unnecessary casual exchanges. Keep technical evidence, summarize steering professionally and never reconstruct missing records.

### D58. Explain inferred skills at the point reviewers assess the product

- **When:** day 4
- **Area:** documentation and submission
- **Context:** The participant requested an explanation of the Inferred label so judges understand why suggested skills do not establish expertise. They approved the corrected demo for upload.
- **Options considered:** Leave the label unexplained; explain it only in the submission text; document its purpose and enforcement in the README with test evidence.
- **Choice:** Add a README section distinguishing contextual suggestions, user review and proficiency, linked to the existing validator tests. Retain the approved demo as an unlisted upload and share its URL directly.
- **Why:** Reviewers can check the rationale against code. This documents existing behavior without introducing a late product change or publishing the unlisted link in the repository.
- **Agent's role:** The participant asked for this explanation and approved the video. Codex checked the label rendering and validator test before describing the behavior, and used the approved cut for upload.
- **Commits:** `497bfc1`, `a70d8e4`.
- **Looking back:** Keep provenance labels and proficiency separate, and explain both in the product documentation.

## Anything else

### Traceability audit, December 7

This audit adds verified commit references and missing dates to existing entries. It does not claim these fields were filled in at the original decision time. Original entries remain available in git history.

- D1 through D46 each have an entry. The file grew across implementation commits rather than being written at the end.
- Historical trailer exceptions: `4ee5b87` and `ceba65a` separate D1/D2 trailer blocks with blank lines; `97e23b4` combines D3/D4 and extra prose; `c09e8b9` combines D5/D6; `005f527` includes extra prose after D12; `b9f65f8` carries D27 but has no Decision trailer. These do not meet the supplied exact trailer format. No squash, rebase, amendment or force push was used to conceal them.
- Older entries originally used narrative bullets and omitted explicit options, area, agent-role or retrospective fields. They now use the required field labels, with unrecorded details identified. Treat those as documentation gaps, not proof that alternatives were weighed. Do not invent historical deliberation to complete a template.
- Future decisions must use the full supplied template, be logged with or before their first implementation, and have one exact `Decision: Dn` trailer per decision on every implementing commit. Commit hashes can be filled in by a subsequent documentation commit.
- Audit method: read full commit bodies, map each decision to tagged commits, and inspect the work-log file history. The D27 exception was confirmed directly in its original commit.

The final editorial review removed casual user quotes from the separate session excerpt file, shortened repeated boilerplate, verified each listed commit against its decision and retained all existing IDs. Forty-two early entries now contain explicit, retrospective comparisons grounded in their original implementation records. These describe the implemented or rejected approaches; they do not prove that both alternatives were explicitly debated at the original decision time. No history was rewritten.

### Evidence recovery, December 7

The recovery uses the original D1–D46 entries preserved before the formatting commit (`git show ed4fbc0^:.worklog/README.md`), their implementing commits listed under each decision, and the primary coding session's model metadata. Original entries record concrete changes, participant steering, failed reproductions and verification. They are the source for the recovered technical summaries, not newly invented conversations.

- **Restored:** recorded technical steering where present, explicit comparisons of the recorded approaches, useful current reflections, and the coding model identified by session metadata.
- **Retrospective:** the 42 fields labeled “Reconstructed comparison” and their December 7 reflections. Their implementation dates remain unchanged; the labels disclose when these fields were expanded.
- **Still historical exceptions:** the six original commit messages listed above do not have the exact required trailer format. This documentation commit cannot change that fact. New commits use exact trailers; original history is preserved.
- **Verification boundary:** the automated checker verifies IDs, fields, references and non-exempt trailers. Its success is not a certification of historical deliberation or organizer acceptance.

Reproduce the source review with `git log --oneline -- .worklog/README.md`, `git show ed4fbc0^:.worklog/README.md`, and `git log --all --grep="Decision: D4" --oneline`. Inspect the full original bodies for the disclosed malformed trailers rather than relying on grep alone.
