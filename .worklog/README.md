# Gu!des work log
| | |
|---|---|
| Stack | Elixir, Phoenix, LiveView; PostgreSQL |
| Interface | Web |
| Coding agent(s) and model(s) | Codex; historical session model identifiers were not recorded in this log and are not inferred |
| LLM used in the agent feature | OpenAI `gpt-5.4-mini`, with a shared $5 test cap |
| Extensions built | Optional CV import, curated video resources, study pacing and progress export |
## D1. Build with Elixir and Phoenix LiveView
- **When:** December 6, before implementation.
- **Area:** Architecture.
- **Context:** Deliver conversational learning with persistent progress in an unfamiliar assigned stack.
- **Options:** Rust/Axum or Elixir/Phoenix/LiveView.
- **Choice:** Elixir/Phoenix/LiveView, approved by the participant.
- **Why:** Integrated realtime UI and authentication reduce integration work under the deadline; accepts a new functional programming model.
- **Agent role:** Compared tradeoffs and wrote plan; participant selected Elixir and asked to begin.
- **Looking back:** Generated foundation plus workspace passes 116 tests; preview runs locally.
- **Commits:** `4ee5b87`, `f5d6a1b`, `ceba65a`.

## D2. Own sessions in Phoenix; persist in PostgreSQL
- **When:** December 6, before implementation.
- **Area:** Authentication/data.
- **Context:** Account-specific learning must survive refresh and AI outages.
- **Options:** Phoenix generated auth or external Supabase Auth; local/hosted PostgreSQL.
- **Choice:** Start generated Phoenix auth and local PostgreSQL; keep deployment database configurable for Supabase.
- **Why:** Idiomatic tested starting point without blocking local development on external accounts; hosted provider still needs verification.
- **Agent role:** Participant suggested Vercel/Supabase as possible services; agent retained them as deployment options, not assumed credentials.
- **Looking back:** Local auth suite passes; real email/hosting remain unverified.
- **Commits:** `4ee5b87`, `ceba65a`.

## D3. Persist AI requests and run durable generation jobs
- **When:** December 6, before request-pipeline implementation.
- **Area:** Agent reliability.
- **Context:** Refreshes, duplicate clicks and provider outages must not lose work or fabricate success.
- **Options:** LiveView-bound tasks or database-backed Oban jobs.
- **Choice:** Oban with account-scoped requests, idempotency keys and bounded retries.
- **Why:** Generation survives page navigation; PostgreSQL avoids an extra queue service. Adds migrations and explicit state transitions.
- **Agent role:** Proposed durability boundaries and failure tests; participant emphasized real agent behavior and failure handling.
- **Looking back:** Real provider evaluation pending secure API configuration.
- **Commits:** `97e23b4`.

## D4 : Authentication visual direction and motion
- **When:** 2026-12-06 (date verified from git during this audit).
- Decision: use an ultramarine/citrus editorial auth layout with self-hosted DM Sans.
- Why: distinct identity while preserving standard, stable auth controls.
- Motion: GSAP DrawSVG and ScrollTrigger; Lenis shares one ticker with teardown and reduced-motion handling.
- Initial validation: asset build succeeded; 126 tests passed. Browser inspection initially timed out.
- Follow-up: browser auth flow and manual motion control verified; D6 supersedes the initial palette.
- **Commits:** `97e23b4`.

## D5 : Profile confirmation and build-only AI
- **When:** 2026-12-06 (date verified from git during this audit).
- Decision: persist account-owned skill profiles with optimistic versions and explicit confirmation; taxonomy remains read-only.
- Why: synonyms and custom skills must be reviewable, and stale tabs must not overwrite newer work.
- Agent role: implement and test contexts, streamed request history, confirmation and failure fallback.
- User steering: live LLM integration comes last; DisabledProvider prevents network calls even if credentials exist.
- Validation: profile tests failed before implementation; browser verified signup, saved message failure, manual taxonomy skill and profile reload.
- **Commits:** `c09e8b9`.

## D6 : Gamma color reference
- **When:** 2026-12-06 (date verified from git during this audit).
- Decision: user requested colors from https://gamma.app/. Sampled live CSS: navy #002253, action #0540ad, vivid blue #0740df, sky #63acf7, cream #faf9f5.
- Why: use the requested reference palette while preserving Gu!des layouts and accessible stationary controls.
- Motion: manual reduction removes Lenis/GSAP styles and persists across auth navigation; re-enabling restores scroll movement. OS preference switching not browser-emulated.
- Final milestone validation: 133 tests pass; asset build and diff checks pass. Desktop/mobile captures reviewed; no material visual regressions. See docs/qa-checklist.md for limits.
- **Commits:** `c09e8b9`.

## D7 : Testable learning flow before live AI
- **When:** 2026-12-06 (date verified from git during this audit).
- Decision: add an explicitly opt-in Elixir sample path and authored sample lessons, labelled preview throughout; no generated or personalized claims.
- Why: participant requests working roadmap, classroom and progress now with LLM disconnected. Production generation remains pending.
- Data: immutable path versions with validated ordered steps, scoped ownership, explicit acceptance and version checks. Preview steps live in versioned JSON, not taxonomy parent links.
- Completion: self-reported, separate from quiz scores and submitted evidence; preserve history across revisions and require review when criteria change.
- Roadmap milestone: 138 tests pass; local migration/assets succeed; browser verifies opt-in draft and explicit acceptance.
- **Commits:** `59bcd9e`.

## D8 : Saved classroom content and honest evidence
- **When:** 2026-12-06 (date verified from git during this audit).
- Decision: persist one sample lesson per step/criteria fingerprint; keep quiz keys server-side and score submitted choices deterministically.
- Why: saved content stays usable without AI; exercise storage, quiz results and self-reported completion are separate evidence types. Code is never executed.
- Validation: 143 tests pass; browser checked quiz result and saved exercise. Coach questions persist without claiming a response.
- **Commits:** `a2747d3`.

## D9 : Completion, revisions and display modes
- **When:** 2026-12-06 (date verified from git during this audit).
- Decision: completion/reopening append events; progress counts current step criteria only. Revisions are drafts until accepted, with stale-version rejection.
- Why: preserve evidence and explain denominator changes; avoid treating quiz results or page visits as mastery.
- UI steering: participant requests GSAP/Lenis motion, light/dark modes, lemon-green/orange accents and licensed Pexels photography. Extend Gamma base rather than replacing navigation.
- References: Google Material 3 foundations/motion, Apple HIG design principles, Microsoft Fluent 2 motion. Use visible state, restrained focused motion, readable content and reduced-motion controls.
- Review fixes: browser-submitted operation tokens make repeated saves idempotent; resume prefers the last unfinished lesson, preserving exploration out of order.
- Validation: both regression tests failed before fixes; 150 tests pass afterward; asset build passes. Desktop 1440px dark and mobile 390px light captures reviewed across roadmap, classroom, progress and workspace.
- Browser: accepted revision preserves history, completion changes remaining effort, display choice persists, manual motion control removes/restores Lenis. Real mobile hardware and live OS preference changes remain unverified.
- Agent practice: Codex implemented the slice and a separate review agent checked code and captures. UI verdict: ship captured layouts; two functional findings fixed with regression coverage.
- Remaining: real goal/gap/path/lesson generation, provider-failure evaluation and hosted deployment are pending. Sample content is not a completed live agent feature.
- **Commits:** `e11ee3d`.

## D10 : Preserve reading orientation across lesson navigation
- **When:** 2026-12-06 (date verified from git during this audit).
- Browser finding: Next/Previous lesson patched content but retained the old scroll position, hiding the new heading on mobile.
- Choice: a lesson-identity hook moves focus and scroll only when the lesson changes; the existing Lenis owner handles an immediate jump, with native scrolling under reduced motion. Saving work does not reposition the page.
- Navigation hover now differs from the selected page and applies only to hover-capable devices, preventing a second apparent active item.
- Validation: 150 Elixir tests and 2 JavaScript navigation tests pass; assets build. Browser replay verified heading focus/visibility on desktop and mobile, with motion enabled and reduced.
- Full journey: workspace → roadmap → classroom → progress at measured 1440px and 390px; saved exercise/quiz/completion, reopening/history, question reload, themes and scroll-linked photography checked. No measured page overflow.
- Limits: real device touch/keyboard and live OS preference changes untested. Unattributed MutationObserver console errors persist without observed flow failure. LLM remains disconnected.
- **Commits:** `ed131d1`.

## D11 : Local console isolation and conversation workspace
- **When:** 2026-12-06 (date verified from git during this audit).
- Diagnostic: no MutationObserver usage in the app bundle; script-free JSON/plain HTML controls were clean. Removing Phoenix's hidden browser-reload frame stopped new errors; restoring it reproduced the error. An early page error listener did not receive it, so the underlying browser/frame integration stack remains unidentified.
- Mitigation: automatic browser reload is opt-in with GUIDES_BROWSER_RELOAD=1; server code reload remains enabled. This affects development only. No errors are suppressed and production behavior is unchanged.
- Workspace: preserve the approved palette, add an independently scrolling central conversation with stationary composer, persistent left navigation and a saved learning board on the right. Mobile switches between conversation/board/profile.
- Board uses account-owned saved goal intent, skills, path and progress; it never fabricates AI goals or gaps. Profile panel switches retain unsaved edits; direct profile links open the editor.
- New messages follow the bottom; reading earlier messages does not trigger an automatic jump. Disabled AI requests show connection pending instead of a futile retry.
- Verification: 152 Elixir tests and 3 JavaScript tests pass; assets build. Browser checked desktop/mobile panels, saved message follow, profile draft retention and dark mode. Fresh workspace tab has no console errors with reload frame disabled.
- Remaining live AI work: goal suggestions, editable generated gaps, personalized path/lesson generation, tutor and real provider failure evaluation. User explicitly keeps the LLM disconnected.
- **Commits:** `946cbcf`.

## D12 : Saved goals, gap comparison and manual roadmap fallback
- **When:** 2026-12-06 (date verified from git during this audit).
- User request: goal-selection and gap-analysis screens connected to roadmap, keeping AI disconnected and current visual design.
- Choice: store role/project/stack intent plus user-confirmed requirements. Match starter graph identities (or exact custom names) against confirmed profile levels. Distinguish missing, below-target, unconfirmed and covered-by-self-report; never claim mastery or infer taxonomy prerequisites.
- Offline flow: user supplies skill, target level, practice criteria and estimate. Uncovered requirements become an explicitly manual draft. No AI suggestions, explanations or quizzes are fabricated; accepted manual paths open practice briefs with evidence and self-reported completion.
- Data: retain multiple roadmaps and their evidence; only explicit acceptance changes the selected path. Previous paths/progress remain accessible from saved-roadmap links. Optimistic goal/profile checks reject stale plans; repeated build requests reuse equivalent drafts.
- UI: replace display dropdown with sun/moon/system icon buttons, accessible names and pressed states. Preferences remain persistent. Goal/gap pages reuse the existing palette, sidebar and motion lifecycle.
- Validation: 158 Elixir tests and 3 JS tests pass. Browser verified desktop goal save, graph/custom gap comparison, mobile manual draft acceptance, practice completion, old-path evidence and system-theme persistence. No browser console errors during this flow.
- Regression fixed: accepting a revision must not unset its own selected-path flag. Failing test reproduced it before the fix.
- Limit: requirements and study estimates are manual fallback choices, not validated curricula. AI goal suggestions and personalized teaching remain deferred by participant request.
- **Commits:** `005f527`.

## D13 : Learning pace without progress penalties
- **When:** 2026-12-06 (date verified from git during this audit).
- Scope: implement the approved plan's study-time preference while live AI remains disconnected.
- Choice: account-owned minutes per session and study days per week, with version checks and database bounds. Start values are explicitly unsaved; concurrent tabs cannot silently overwrite preferences.
- Estimates: round total/remaining effort up to sessions, then weeks assuming one session per study day. They are approximate effort, not calendar finish dates, reminders or automatic lesson splitting.
- Integrity: preference saves do not write learning paths, lessons or evidence. Completed work stays complete; missed days never reset progress.
- UI: extend the established Gamma palette and shared LearningMotion/Lenis lifecycle; native labelled numeric inputs, saved/unsaved states, responsive form and sun/moon controls.
- Verification: domain and UI tests failed before implementation. Browser verified save/reload, full-path versus remaining estimates, desktop light and narrow-screen dark forms; measured no horizontal overflow and no console errors. Automated release totals recorded in QA notes.
- **Commits:** `c5acbd9`.

## D14 : Progressive study setup and compact workspace navigation
- **When:** 2026-12-06 (date verified from git during this audit).
- User steering: softer text fields, rising step transitions, collapsible sidebar, gradients and a more spacious outline/content/companion classroom.
- Choice: progressively enhance the existing saved pace form into minutes → days → review. Validate each field before advancing; keep both inputs mounted, preserve Back values, and persist only on explicit Save. GSAP entrance has reduced-motion and teardown handling; existing Lenis remains the only scroll owner.
- Navigation: remember expanded/compact mode locally across workspace, roadmap and classroom, with labelled icon controls. Narrow screens use a scrollable icon strip rather than compressing lesson text.
- Presentation: soften input borders/shadows, retain visible keyboard focus, broaden workspace surface, add restrained palette gradients, widen classroom and keep its outline/lesson footer accessible.
- Browser regression: LiveView could replace panel nodes after Save and reveal two steps. Added failing replacement-node test, refreshed panel references and stable IDs, then verified only Review remains visible after Save.
- Validation: full Elixir suite and JS checks; browser reviewed desktop classroom, mobile workspace and dark/reduced-motion study flow, Back retention and collapsed navigation. No console errors observed. No AI or videos fabricated; LLM remains disconnected.
- **Commits:** `dbc551f`.

## D15 : Workspace resume and classroom orientation
- **When:** 2026-12-06 (date verified from git during this audit).
- User request: continue Creatify/Udacity-inspired refinement with AI disconnected.
- Choice: direct resume card on the learning board; saved goal takes precedence over older profile intent. Conversation width, composer and artifact styling follow the existing design.
- Classroom: show position in the course and real self-reported completion in the outline; update on completion/reopening. Add accessible anchors to learning, practice, quiz (when present) and completion without hiding content or changing evidence semantics.
- Verification: new outline test failed before implementation. Browser tested board → resume → classroom, mobile anchors/focus, completion 1/2 → 2/2 → reopening 1/2, preserved evidence, desktop light and narrow dark layouts. No observed console errors or horizontal page overflow.
- Release: 166 Elixir tests, 6 JS tests and asset build. Live AI, generated teaching and video search remain disconnected.
- **Commits:** `cf4542d`.

## D16 : Resume classroom work without overwriting drafts
- **When:** 2026-12-06 (date verified from git during this audit).
- Choice: lesson-keyed transient LiveView drafts for exercises/questions during classroom navigation. Explicit Save remains the persistence boundary; leaving or refreshing loses unsaved drafts and the exercise form states this.
- Saved exercises can be copied into an empty editor. Restore looks up entries within the current account and lesson, rejects other entry kinds and refuses to overwrite nonempty drafts. Original evidence stays immutable.
- Presentation: expandable saved-work history, bounded code wrapping, clear empty history and completed-board state. Restore uses the existing Lenis scroll owner and focuses the editor.
- Verification: draft navigation test failed before implementation. Browser verified lesson isolation, draft recovery, save/restore and overwrite protection on desktop and narrow layout; no observed console errors or horizontal overflow.
- Release: 168 Elixir tests, 7 JS tests and asset build. No LLM connection or provider testing; no generated teaching claimed.
- **Commits:** `382b8a1`.

## D17 : Softer controls and left navigation at every size
- **When:** 2026-12-06 (date verified from git during this audit).
- User correction: remove colored textbox borders, reduce heavy blue, retain a left sidebar instead of horizontal navigation.
- Choice: borderless soft-shadow inputs, neutral focus shadows, slate-blue actions and pale selected surfaces. Mobile mounts a compact left rail; expansion overlays content instead of squeezing it.
- Verification: failing mobile-default hook test now passes. Browser checked vertical rail, expand/collapse, board → classroom, zero-width field borders, shadows, desktop layout and no mobile page overflow; no console errors observed. LLM remains disconnected.
- **Commits:** `c778f96`.

## D18 : Find saved classroom work by type
- **When:** 2026-12-06 (date verified from git during this audit).
- Ruling: refine saved evidence retrieval while provider-dependent features remain deferred under the user’s LLM-last instruction.
- Choice: All, Exercises, Questions and Activity filters within the existing companion. Reads stay account/lesson scoped; switching lessons resets the filter. All writes refresh the selected category without changing saved evidence or progress semantics.
- UX: native pressed buttons, wrapping controls, category-specific empty states; retain borderless fields, quiet colors and left sidebar.
- Verification: failing filter test first, then 169 Elixir tests and 8 JS checks. Browser verified empty Questions, save → visible question, exercise isolation, expanded saved text, desktop/mobile layouts and no console errors or horizontal overflow. LLM remains disconnected.
- **Commits:** `a50cdfd`.

## D19 : Review manual path changes without losing evidence
- **When:** 2026-12-06 (date verified from git during this audit).
- Choice: edit effort and completion criteria on manual roadmaps, then review a version before explicit acceptance. Keep server-owned keys/outcomes and optimistic revision checks; reject invalid estimates and stale tabs.
- Progress history resolves readable lesson titles across versions. Changed criteria require fresh completion; unchanged criteria preserve it. Editor receives keyboard focus, fields retain borderless shadows.
- Verification: failing LiveView tests before implementation; desktop revision 50→55 minutes retained 1/2 completion, mobile cancel did not save. Progress titles and classroom resume verified, no overflow at 390px or observed console errors. Full suite 172 Elixir / 8 JS passes. LLM remains disconnected.
- **Commits:** `e4b1f5c`.

## D20 : Prepare release and real-mail configuration without enabling AI
- **When:** 2026-12-06 (date verified from git during this audit).
- Choice: Phoenix-generated release/migration helpers and environment-only Resend sender configuration. Production requires mail settings rather than silently capturing login mail; development/test adapters stay local. No provider account provisioned or mail sent.
- Verification: configurable-sender test failed before implementation, then passed with the 172-test suite; production assets/release assembled locally. Generated output excluded from git. A local macOS build is not a hosted/Linux deployment.
- Handoff: document runtime/database TLS requirements, hosted acceptance checks and all deferred LLM capabilities. DisabledProvider remains the default even with API environment values.
- **Commits:** `91003b4`.

## D21 : Make orientation consistent across the learning journey
- **When:** 2026-12-06 (date verified from git during this audit).
- User feedback: overall design/menu still unsatisfactory. Review found changing navigation, duplicated header links and a buried next action.
- Choice: shared grouped left menu, compact account disclosure and one header for display controls. Preserve classroom outline, panel draft behavior and established palette. Mobile expanded menu is bounded to the viewport.
- Accepted roadmaps expose the next lesson and completed/current/upcoming states; draft revisions do not inherit active-path progress. Test failed before implementation, then 173 Elixir tests and 8 JS checks passed.
- Browser: desktop workspace/roadmap, mobile sidebar preferences/account menu, continuation to classroom and dark/light modes verified. No observed console errors or horizontal overflow; viewport reset. Model integration is the next phase; DisabledProvider stays enabled.
- **Commits:** `6da07a4`.

## D22 : Explicit OpenAI skill-discovery activation
- **When:** 2026-12-06 (date verified from git during this audit).
- User authorized connecting OpenAI. API credentials are not configured locally; subscription eligibility and key setup remain user-owned. No account identity or credential recorded.
- Choice: AI_PROVIDER=openai opt-in with required key/model; default remains disabled and tests ignore shell activation. Hidden-input terminal launcher stores no secret file and prevents a second server on the same port.
- Workspace labels discovery enablement honestly and permits explicit retry of earlier disabled requests. Other generation operations remain deferred. Test failed before implementation; 174 Elixir tests pass. No live API request claimed.
- **Commits:** `6891f91`.

## D23 : Introduce the product before the workspace
- **When:** 2026-12-06 (date verified from git during this audit).
- User requested an Attio-inspired app preview, GSAP/Lenis landing page, signed-in welcome and sun/moon-only display controls. Built a public LiveView homepage with four explicitly illustrative tour screens and account-aware signup/return actions.
- Motion uses scoped GSAP cleanup and the existing single Lenis owner. Removed visible motion controls; OS reduced-motion still suppresses smoothing/animation. Optional-control guards prevent hook errors.
- Verification: landing tests failed before implementation; 176 Elixir / 9 JS checks pass. Desktop/mobile tour, anchor focus, welcome and route return reviewed with no console errors or horizontal overflow. No live AI calls made or claimed.
- **Commits:** `2c6e546`.

## D24 : Richer workspace color roles
- **When:** 2026-12-06 (date verified from git during this audit).
- User requested purple, green and orange. Violet owns actions, aubergine owns navigation, citrus marks selected destinations, green marks progress and orange warms highlights. Keep readable lesson surfaces and borderless fields.
- Shared tokens cover light/dark modes; sidebar colors also apply to mobile and the illustrative public tour. No model integration changes.
- Verification: 176 Elixir tests and asset build pass. Public tour reviewed on desktop and mobile in light/dark themes; no console errors or horizontal overflow observed. This pass changes presentation only.
- **Commits:** `2b19310`.

## D25 : Keep quality evidence tied to the five capabilities
- **When:** 2026-12-06 (date verified from git during this audit).
- User prioritizes offline testing before spending API credits. Added a release checklist mapping existing tests to demo gates, WCAG 2.2 AA and OWASP ASVS references, and a three-minute rehearsal sequence.
- Verification: 176 Elixir tests and 9 JavaScript checks pass without live model calls. Full manual standards audit and real-agent demo remain explicitly pending; automated passes are not certification.
- **Commits:** `7f07ce7`.

## D26 : Guided entry before the learning workspace
- **When:** 2026-12-06 (date verified from git during this audit).
- User testing exposed a misleading tour CTA, crowded navigation and inconsistent auth. Researched staged questions, progressive disclosure, answer review and modal accessibility; recorded the revised journey in docs/product/guided-journey.md.
- Next design uses resumable skills/goal questions, explicit path choice, then a focused classroom. Auth/OAuth and durable draft requirements are specified, not claimed implemented. Keep LLM disconnected for interaction tests.
- **Commits:** `d7a5cb3`.

## D27 : Implement the focused offline journey
- **When:** 2026-12-06 (date verified from git during this audit).
- Added authenticated, durable skills/goal/rhythm questions, review, local practice path and explicit acceptance into classroom. Three main nav items replace the crowded menu; login uses branded SVG motion and a single password form with email recovery.
- GSAP animates question changes; OS reduced-motion remains respected. Mobile sidebar contrast and save status corrected. LLM remains disconnected; target selection and practice estimates are explicitly manual.
- Final review: fixed stale settings overwrite with baseline checks and explicit replacement; fixed post-plan version race by returning the transaction snapshot. Regression tests observed RED before fixes. 182 Elixir and 11 JS tests pass; desktop/mobile browser flow checked. Google OAuth and generated recommendations remain pending.
- **Commits:** `b9f65f8` (original implementation omitted its trailer; see audit below).

## D28 : Fresh learner entry and bounded API testing
- **When:** 2026-12-06 (date verified from git during this audit).
- Reset only the synthetic learner’s learning records at their request; preserved login and created separate QA credentials outside the repo. Default login now resumes /continue, which sends fresh users to /start.
- User authorized a $5 total test cap. Reserve five cents per attempt atomically in shared persistent storage, at most 100 calls; restrict model/request/output size and fail closed. No refunds for uncertain calls, no reset with account data.
- Regression tests cover fresh entry, transport blocked at budget exhaustion and model rejection. API key and live call are pending local setup; no live connection is claimed.
- **Commits:** `55860b6`.

## D29 : Repair API launcher before key entry
- **When:** 2026-12-06 (date verified from git during this audit).
- Single-quote the literal $5 notice so strict Bash does not expand a missing positional argument. A PTY regression test reproduces the failure then verifies startup with mock executables, no network and no exposed credentials.
- **Commits:** `6259c9c`.

## D30 : Verify the live connection without contaminating learner data
- **When:** 2026-12-06 (date verified from git during this audit).
- One live skill-discovery request from a separate QA account succeeded on its first attempt, persisted across reload and reserved $0.05 of the $5 allowance. No further paid request was sent.
- Read-only checks found zero profiles, goals, paths, journey drafts or AI requests on the learner test account. Found an unresolved quality issue: a target language was included among proposed skills; proposals were not confirmed.
- **Commits:** `ce1aa7b`.

## D31 : Connect reviewed AI planning and saved lessons
- **When:** 2026-12-06 (date verified from git during this audit).
- Separate current experience from aspirations in discovery prompts and clause filtering. Add validated roadmap proposals and on-demand lessons with explanations, examples, exercises and server-graded quizzes. Learners review proposals and accept paths before lessons. Preserve the shared $5 guard. Cache by owner/operation/context, invalidate proposals when skills change, and check lesson fingerprints. Final review found three regressions; failing tests preceded fixes. Keep model output as escaped data and quiz keys server-side. Live QA: discovery excluded the desired stack; roadmap failed validation then succeeded on explicit retry; lesson succeeded and quiz persisted at 2/2. Seven total attempts reserve $0.35, leaving $4.65. Learner account remains fresh. 192 Elixir tests pass. Desktop and 390px mobile checked; no console errors or horizontal overflow observed. Tutoring/video discovery remain pending.
- **Commits:** `ea0ef3c`.

## D32 : Conversational setup and local CV reading
- **When:** 2026-12-07 (date verified from git during this audit).
- Apply Typeform’s one-question pattern: saved single choices reveal the next question; typed answers stay editable. Use native document scrolling in setup, GSAP entry/step motion, local typing examples and real request status. Read PDF/TXT CVs locally with PDF.js; review a bounded text excerpt before saving or sending it through the existing capped discovery pipeline. Never upload the source file or accept extracted skills without review. Preserve the shared $5 ledger and learner data. Verification: 195 Elixir and 15 JS checks pass; assets build. Browser covers mobile/short-height scroll to footer, animated prompts, PDF extraction/review/reload, explicit AI review and saved choice progression. Real clicks exposed reserved button-value collision; fixed with named choice payload. One live QA discovery reserves another $0.05; ledger $0.40/$5. Learner account untouched.
- **Commits:** `bda3713`.

## D33 : Extract CV skills directly; make corrections free and visible
- **When:** 2026-12-07 (date verified from git during this audit).
- Replace the raw-CV copy/truncation flow with server-redacted, bounded AI discovery and a durable editable chip review. Phone/email/URL output is excluded; custom Microsoft technologies remain valid. No model calls for chip add/remove, manual skill review or motion. Replace stacked input/result panels with focused states and a responsive animated journey map; retain native scrolling, reduced motion and explicit confirmation before profile/path use. Typeform one-question flow informed the interaction, not its visual identity. QA uses automation-qa only; synthetic long CV live extraction excluded contact details and future Elixir/Phoenix goals. Shared $5 ledger remains unchanged (50 cents reserved after this test); learner account untouched. Final review fixed: client contact filtering before LiveView logs, late-roadmap response isolation, UTF-8/maximum skill-list bounds, and Back restoring saved chips; each reproduced RED→GREEN. Validation: 201 Elixir and 16 JS tests; live synthetic CV and measured 390×666 / 1365×600 browser checks. Details: docs/qa/2026-12-07-skill-discovery.md.
- **Commits:** `360dee9`.

## D34 : One coordinated GSAP and Lenis motion system
- **When:** 2026-12-07 (date verified from git during this audit).
- User asked for authored experience beyond literal suggestions. Use one GSAP-driven Lenis owner for journey navigation, directional question timelines, bounded choice staggers, Flip chip reflow and chapter-based map progress. Preserve native touch/nested controls and reduced motion; no extra LLM calls. QA confirmed real Flip transforms, Lenis wheel scrolling to mobile Continue, incoming heading focus and return to the top after long review. Regression tests cover owner reuse, reduced motion and no competing native scroll.
- **Commits:** `610be16`.

## D35 : Align discovery contracts and propose supported foundations
- **When:** 2026-12-07 (date verified from git during this audit).
- Failed full-CV request had invalid_output; raw rejected response was not retained, so its exact violation is unknown. Reproduced schema/validator mismatch: constrain count, lengths and taxonomy IDs in structured output; concise excerpts keep the existing token bound. Permit closely supported inferred foundations from completed projects; label durable editable chips and force unknown proficiency. Explicit re-analysis bypasses obsolete prompt results; no automatic paid refresh. Live QA only: a 14k synthetic CV returned 20 skills on attempt one, excluding contacts/aspirations; React/Supabase ecommerce returned six proposals, four inferred. Two attempts reserve $0.10; shared ledger $0.75/$5. Learner records untouched. Regression checks cover schema bounds, inference proficiency, durable removable labels and old-cache replacement. Full validation recorded in docs/qa/2026-12-07-skill-discovery.md.
- **Commits:** `2687292`.

## D36 : Visible journey back navigation
- **When:** 2026-12-07 (date verified from git during this audit).
- Add a sticky header arrow for skill review, pending/failed extraction and later questions; initial input has Home. Back preserves typed skills and makes no paid request. LiveView regressions reproduced before fix. Full suite exposed same-second old-prompt cache ordering; exclude obsolete discovery versions from lookup. 205 tests and asset build pass. No learner data writes or AI calls.
- **Commits:** `840f547`.

## D37 : Goal-led AI planning and stable saving feedback
- **When:** 2026-12-07 (date verified from git during this audit).
- Goal submission automatically requests a proposal; review leads to study time and a saved roadmap. Back reuses reviewed focus; goal changes clear obsolete targets. Manual target entry remains for disconnected mode. Debounced inputs and a settled, fixed-layout save state stop per-keystroke swaps. Live QA browser completed goal → real proposal → pace → roadmap; learner untouched. 206 Elixir and 19 JS tests pass; assets build.
- **Commits:** `372b3d5`.

## D38: Connected gaps, honest progress and curated video resources
- **When:** 2026-12-07 (date verified from git during this audit).
- Add GSAP milestone routes to proposed focus, accepted roadmap and classroom, with visible gap labels, current/done/upcoming states and a destination flag. Completion criteria use green check icons without claiming completion. Guidance is smaller and italic. Respect reduced motion and do not replay on unchanged saves. Embed publisher-verified supplementary YouTube videos for RAG and AI engineering/OpenAI lessons. Curated matching is explicit; unmatched topics have no fabricated video. Extended video time is separate from practice estimates. Preserve all learner data and make no additional LLM requests. Remove em dashes from interface copy and decision logs at user request. Five capabilities remain profile, reasoned gaps, timed path, persisted progress and real model discovery/planning/lessons; live tutoring remains honestly disconnected.
- **Commits:** `8334d63`.

## D39: Visible comparison and portable progress
- **When:** 2026-12-07 (date verified from git during this audit).
- Bring current versus required levels, gap status and starter-graph provenance into journey and matching roadmap. Scope comparisons to the goal that produced the path; keep custom skills explicit and unknown proficiency unconfirmed. No learner data changes.
- Add a pace-based next-session timebox, completion target and copyable progress report. Elixir derives reports from accepted versions; exclude raw saved answers and separate exercises, quiz attempts and self-reported completion. Clipboard failures select text and explain manual copying. Correct AI source label.
- Regression checks cover account isolation, stale goal mismatch, raw-answer exclusion, AI-failure answer preservation, revision history and clipboard rejection. QA browser verified graph IDs, current/required levels, session timebox and successful report copy; 390px page has no horizontal overflow. No new AI requests. Validation details in docs/qa/2026-12-07-end-to-end.md.
- **Commits:** `10fe5e9`.

## D40: Contain provider exceptions and document idiomatic Elixir choices
- **When:** 2026-12-07 (date verified from git during this audit).
- **Context:** Participant shared organizer guidance emphasizing idiomatic core code, agent steering and graceful AI failure. They also relayed removal of the work-log line cap.
- **Finding:** A test adapter exception reproduced an uncaught error after an AI request became running. Unexpected adapter return shapes had the same failure boundary weakness.
- **Options:** Rescue the entire Oban job, depend only on job retries, or contain unexpected adapter failures at the provider call.
- **Choice:** Narrow provider-call rescue and result-shape checks return a terminal provider_error. Keep database errors and process supervision visible to Oban. Existing transient response retries remain bounded.
- **Why:** A failed external call must not block future learner requests or expose raw provider details. Broad rescue would conceal database and implementation failures.
- **Agent role:** Inspected supervision and context boundaries, wrote a failing reproduction, applied the narrow fix and verified new requests are allowed afterward. Participant supplied the judging emphasis and prioritized reliability over more decorative features.
- **UX:** Shared actionable explanations cover missing configuration, rejected credentials, timeouts and invalid output. Saved answers and practice remain available.
- **Validation:** 214 Elixir tests and asset build pass. No learner account writes, live API calls or deliberate production failures. The release includes a focused review document and a three-minute recording checklist; live recording remains pending.
- **Log policy:** Preserve useful decision detail rather than compressing to 200 lines. Retain the original challenge document unchanged; record the organizer clarification as supplied by the participant.
- **Commits:** `ddc4d41`.

## D41: Make completed timeline stages visible
- **When:** 2026-12-07 (date verified from git during this audit).
- Participant identified empty foundation and earlier-stage circles during acceptance testing and supplied a Proxify reference.
- Setup header and desktop/mobile maps now check passed chapters; deriving them from the current stage clears checks when returning to an earlier chapter.
- Learning routes show the confirmed foundation with a green check. Lesson checks still depend on recorded completion, not navigation or an AI proposal; reopening clears them.
- Added failing regressions for forward/back setup navigation, both responsive maps, confirmed foundation and reopened lesson rendering. No account reset or model requests are needed for this visual correction.
- Validation: 216 Elixir tests passed, asset build passed, and diff whitespace checks passed. Learner CV-upload acceptance remains next.
- **Commits:** `afe10ca`.

## D42: Resolve catalogue identities before validating AI plans
- **When:** 2026-12-07 (date verified from git during this audit).
- Participant's CV-derived Microsoft platform profile plus SPFx/React experience and forward-deployed AI goal repeatedly failed gap analysis. Three existing requests each failed after two attempts in about 24 seconds.
- Instrumented a reproduction and observed a valid catalogue ID 558 paired with the generated label Azure OpenAI; the canonical catalogue name is OpenAI API. Exact name/ID validation rejected the entire otherwise useful plan.
- Decision: catalogue IDs are authoritative for AI proposals. Elixir resolves canonical labels before validation. Unknown IDs remain rejected, custom skills retain null IDs, and manual goal validation stays strict. This avoids asking the model to reproduce redundant identity data perfectly.
- Tightened planning schema with catalogue-ID enum, list/text limits and practice-minute bounds. Kept bounded retries and the shared budget. Diagnostics retain usage and boolean validation checks, not raw model responses or learner text.
- Added a failing reproduction, then regression checks for canonical names, invalid IDs, custom skills and outbound schema constraints. Changed the goal heading to What would you like to achieve next? and made failed-request retry explicit.
- Validation: 218 tests and asset build passed. Live retry of the participant's unchanged saved scenario succeeded on attempt one in about two seconds, showing AI Engineering, RAG and Azure with SPFx-related reasoning. Proposal left unaccepted for participant review. This timing is one observed run, not a latency guarantee. No account reset.
- **Commits:** `3b9000d`.

## D43: Clarify classroom results, final steps and sidebar hierarchy
- **When:** 2026-12-07 (date verified from git during this audit).
- Participant found quiz results detached from unselected-looking answers and final-lesson navigation confusing. Added tests reproducing missing selected-state feedback and missing end-of-path guidance.
- Restore saved selections, mark checked answers with red cross/Incorrect or green check/Correct, and show explanations beside their question. Editing clears stale grading until resubmission. Elixir still grades and stores each attempt; no LLM calls added.
- Added brief GSAP verdict reveal respecting OS and manual reduced-motion preferences, with lifecycle cleanup. Neutralized leading Correct in generated explanations so wrong selections do not receive a contradictory verdict.
- Final lesson explains that there is no next lesson; unfinished steps offer Review completion before progress. Visiting or passing a quiz still does not claim completion.
- Sidebar goal now uses regular 13px text with a short expandable preview, keeping progress and lesson navigation visible.
- Validation: 220 Elixir tests, 21 JavaScript tests and asset build passed. Browser verified existing saved right/wrong selections, icons and actual green/red border colors plus smaller sidebar typography. No learner attempts or progress were changed during verification.
- **Commits:** `c42f51a`.

## D44: Keep overall familiarity separate from individual proficiency
- **When:** 2026-12-07 (date verified from git during this audit).
- Investigated the participant's one-lesson path. The AI proposed RAG, MS 365 and AI Engineering, but setup assigned the overall intermediate answer to all 20 CV skills. The deterministic gap calculation then correctly excluded two incorrectly rated skills.
- Decision: setup skill mentions remain unknown until individually assessed. Overall familiarity remains experience context, never blanket proficiency. Planning receives explicit unknown skill levels; extraction and planning prompts distinguish AI tool use and job titles from implementing, evaluating or deploying AI systems.
- Kept existing accepted paths and learner evidence unchanged. Updated setup copy and invalidated obsolete discovery prompt caches so explicit rediscovery uses the new instructions.
- Validation: reproduced the original failure in a regression test, then verified three retained steps, confirmation gaps, acceptance and completion. Reproduced old-cache reuse before fixing it. All 221 Elixir tests and asset build pass.
- Live QA: synthetic TXT CV with SPFx/React/Shopify and ChatGPT/Copilot use produced no inferred RAG or AI Engineering skills. All 11 saved skill levels stayed unknown. Goal generated three retained lessons covering retrieval, access control and evaluation. CV extraction, plan generation and all three lessons succeeded on attempt one. Exercised saved work, 1/2 then 2/2 quiz attempts, next/previous lesson controls, explicit completion and 3/3 progress surviving reload. QA completion entries are synthetic workflow tests, not evidence of learning mastery. Participant account was not reset or rewritten. PDF upload was not rerun in this check.
- **Commits:** `943266e`.

## D45: Reduce goal typography and clarify learning-page copy
- **When:** 2026-12-07 (date verified from git during this audit).
- Replaced the full learner goal as the roadmap heading with Your learning path. Preserved the full text below it at regular 16px desktop / 14px mobile, bounded reading width and safe wrapping. Applied the same goal treatment to progress, goals and setup review; page headings now top out at 32px in the shared path header.
- Replaced vague progress, schedule, gap and setup headings with direct labels. Corrected the roadmap's singular step count. No AI calls or learner-data changes required.
- Cross-page browser review exposed an existing workspace crash: ready lesson and planning results were rendered as skill-discovery responses. Added a failing regression, then limited the conversation stream to discovery requests on mount and updates while retaining account-wide busy detection. Saved results and histories remain intact.
- Validation: 222 Elixir tests pass; asset build passed. Browser checked roadmap, progress, gaps, schedule, setup and workspace at desktop and 390px widths without horizontal overflow. Visually inspected roadmap desktop/mobile and desktop progress/workspace. Verified workspace recovery against actual saved planning and lesson results. Impeccable context launcher was unavailable; used project context and manual browser verification.
- **Commits:** `5cff49c`.

## D46: Verify typed learning and provide a planning-outage alternative
- **When:** 2026-12-07 (date verified from git during this audit).
- Participant asked for a real LLM typed-input test and useful recovery when AI is unavailable. Used an isolated QA account; preserved the participant's accepted path and work.
- Live planning correctly treated AI tool usage as distinct from implementation experience, but omitted explicitly requested deployment while following a preference for three requirements. Removed that preference and required coverage of requested outcomes, with fundamentals before advanced AI work and a deployment/operations milestone when requested.
- Lesson instructions now require definitions, expanded acronyms and prerequisite explanations for unfamiliar skills. Advanced concepts must be taught rather than inferred from tool usage. Versioned all request caches to prevent new requests from reusing obsolete prompt results; existing saved lessons remain intact.
- A failed planning request previously offered retry but no direct no-AI continuation. Added an optional, clearly labeled manual skill path after failure. Saved answers and retry remain available; this fallback does not claim AI gap analysis. Existing lesson briefs remain usable during lesson-generation failures.
- Validation: reproduced the missing fallback and obsolete-cache reuse in failing tests, then passed all 223 Elixir tests. Controlled timeout regression continues through manual selection, pacing, review and path acceptance without another model request.
- Live QA: typed SharePoint/React/Shopify experience plus ChatGPT/Copilot usage, explicitly no RAG or AI deployment experience. Revised live plan returned four retained steps: AI fundamentals, RAG, evaluation and deployment. Generated lessons explained LLMs/prompts/backend boundaries and RAG/chunking/embeddings/vectors. Saved exercise, 2/2 quiz, synthetic completion, next lesson and 1/4 progress after reload worked. Synthetic completion verifies workflow only. Outage recovery was tested automatically, not by disabling the live provider.
- **Commits:** `82a5fa5`.

## Traceability audit, December 7

This audit adds verified commit references and missing dates to existing entries. It does not claim these fields were filled in at the original decision time. Original entries remain available in git history.

- D1 through D46 each have an entry. The file grew across implementation commits rather than being written at the end.
- Historical trailer exceptions: `97e23b4` combines D3/D4 and extra prose; `c09e8b9` combines D5/D6; `005f527` includes extra prose after D12; `b9f65f8` carries D27 but has no Decision trailer. These do not meet the supplied exact trailer format. No squash, rebase, amendment or force push was used to conceal them.
- Many older entries use narrative bullets and omit explicit options, area, agent-role or retrospective fields. Treat those as documentation gaps, not proof that alternatives were weighed. Do not invent historical deliberation to complete a template.
- Future decisions must use the full supplied template, be logged with or before their first implementation, and have one exact `Decision: Dn` trailer per decision on every implementing commit. Commit hashes can be filled in by a subsequent documentation commit.
- Audit method: read full commit bodies, map each decision to tagged commits, and inspect the work-log file history. The D27 exception was confirmed directly in its original commit.

### D47. Preserve history and disclose work-log gaps
- **When:** Day 4, December 7, during the participant's work-log review.
- **Area:** Documentation and traceability.
- **Context:** The participant restated the required template and commit-link rules. An audit found incomplete fields and malformed or missing historical trailers.
- **Options considered:** Rewrite old commit messages; add verified references and disclose exceptions in a new commit.
- **Choice:** Preserve history, add existing commit hashes and missing dates, and document the exceptions explicitly.
- **Why:** The brief prohibits history rewriting. A later reference improves navigation but cannot retroactively satisfy an omitted trailer. Historical alternatives not recorded at the time remain unknown.
- **Agent's role:** The participant challenged adherence to the supplied process. Codex inspected the log and commit bodies, acknowledged omissions and added verifiable references without claiming full compliance.
- **Commits:** This documentation commit is tagged `Decision: D47`; its hash can be resolved with `git log --grep='^Decision: D47$'`.
- **Looking back:** Use the full template and validate trailers before every implementing commit. Audit should have happened earlier.
