# Gu!des — Complete Product Plan

Date: 5 December 2026
Status: consolidated product plan; Elixir, Phoenix and LiveView selected. Implementation plan prepared on 6 December 2026.
Repository: https://github.com/Emmanueladegor/guides
Product name: Gu!des (working name); repository slug: guides.

This is the current product plan. It replaces the earlier incremental design document and visual mockups as the planning reference. Confirmed requirements are described directly; implementation recommendations and remaining decisions are labelled. The selected application stack is Elixir, Phoenix and LiveView.

## 1. Purpose and audience

Gu!des takes a developer's current skills, experience and goal and produces a personal learning path they can work through step by step. Goals can be a role, a project or a new stack. Developers may have limited or extensive experience; neither seniority nor a stack-change goal is required.

The product answers: What do I need to learn? Where should I start? How long might it take? What have I completed? What should I do next?

The experience combines a Slack-like persistent conversation with structured learning artifacts and a Udacity-like classroom. The agent drives discovery, personalization and guidance; the application reliably stores and presents the outcomes. The user can access their path and progress without searching chat history.

## 2. The five core capabilities

| Required capability | Gu!des behavior | Acceptance evidence |
|---|---|---|
| Skill profile | Capture current skills, levels, experience and selected goal; support free text, synonyms, custom skills and corrections | Confirm a profile and reload it in the same account |
| Gap analysis | Ground target requirements in the supplied graph; explain missing skills; permit additions/removals | Show why each gap matters and demonstrate an edit |
| Learning path | Generate ordered modules/steps, outcomes, prerequisites, completion criteria and approximate time estimates | Open and accept a roadmap with step and total effort estimates |
| Progress check | Record completed/current/upcoming work, evidence and next action; explain changes when the path changes | Complete a step, resume it after reload and accept a revision without losing relevant progress |
| Agent feature | Real LLM-driven skill interpretation, goal suggestions, gap reasoning, path/lesson generation, tutoring, feedback and adaptation | Demonstrate live personalized output and recovery from a failed call |

## 3. Product principles

- Conversation is the entry point. Ask one useful question at a time and offer selectable suggestions without restricting free text.
- Goal suggestions and learning content come from the LLM, not a manually authored catalogue. Role/project/stack labels are ordinary interface choices.
- The supplied graph grounds interpretation; it does not restrict vocabulary or define a complete curriculum. A taxonomy parent is not automatically a prerequisite.
- The user reviews important interpretations and confirms goals, accepted paths and consequential revisions.
- Record evidence honestly. Viewing content, passing a quiz, self-reporting completion and receiving AI feedback are different events.
- Keep the experience simple: clear next action, persistent context, recoverable drafts and understandable errors.
- Motion explains changes and supports the desired rich experience while preserving stable reading, navigation and input.

## 4. Full user journey

### 4.1 Account entry

The user signs up or logs in. New accounts enter a welcome conversation; returning users resume their saved workspace with access to their latest lesson. Logout ends the session. Authentication method is undecided; GitHub and email login were discussed but not selected. Include the recovery/error behavior appropriate to the chosen method.

Every profile, conversation, path, lesson and evidence record belongs to an authenticated user. Authorization and session handling are enforced by application code, not the LLM.

### 4.2 Conversational skill discovery

The agent asks what the user knows and has worked on. The user can type naturally, click suggested skill chips or combine both. For example, “I use MS SQL and build Power Automate flows” produces proposed normalized skills; it does not automatically establish proficiency.

The agent maps synonyms/abbreviations to existing graph entries, distinguishes related-but-not-equivalent skills, asks about ambiguity and proposes custom skills where the graph is missing a concept. Show editable proficiency and experience inputs when needed. Preserve original wording, normalized identity and provenance. Avoid duplicate synonymous entries. Confirm the profile before relying on it for the accepted path.

### 4.3 Goal discovery and confirmation

Ask about interests or desired direction. Generate personalized goal cards supporting role, project and stack goals. Users can choose a suggestion, modify it or state their own ambition. Clarify what success means and collect optional available study time or target date. Do not promise employment or mastery from a generated plan.

The user confirms one goal. Suggested hackathon scope: one active learning goal/path per account, with saved conversation history and archived revisions. Concurrent active paths are not necessary for the core journey.

### 4.4 Editable gap analysis

The agent proposes the target skills and explains the difference from the confirmed profile: existing foundation, concepts requiring adaptation and new learning. Show why each requirement serves the goal and whether it is from the supplied taxonomy or a custom addition.

Users can correct skill levels and add/remove requirements. Explain the consequence of removing a needed prerequisite; do not silently restore it. If there is no apparent gap, offer a validation task or goal refinement rather than inventing a deficiency. Validation exercises are identified as checks, not missing skills.

### 4.5 Roadmap generation and acceptance

Generate a roadmap with ordered modules and steps. Each step has an outcome, rationale, skill references, prerequisites where applicable, estimated effort and completion criteria. Provide approximate total effort and, when availability is known, an indicative pace. Do not present estimates as guarantees or double-count prerequisite work.

An Open roadmap card appears in the conversation and the artifacts panel. Opening reveals the plan; it does not accept it or complete anything. The user can request revisions. Accept path saves an active version. Start learning opens its first lesson; Resume learning returns to the saved position. The roadmap is the overview of the same learning path, not a separate course to pass.

### 4.6 Personalized classroom

The LLM assembles a lesson using the accepted step, profile, goal, prerequisites, time preference and relevant prior evidence. Each lesson contains: objective, approximate effort, explanation, code/worked examples, practical exercise, completion criteria and quiz. Relevant YouTube videos are optional enrichment.

Generate a lesson when selected, validate and persist it, then reuse that saved version on return. Do not silently regenerate on every visit. Navigation into an ungenerated lesson shows a real generation state and retry on failure. Suggested MVP: no automatic background generation of an entire course.

The user reads, works in their own environment, asks the contextual coach for explanations or hints, submits code or written reasoning, and answers quizzes. Content may adapt in depth through follow-up conversation. If the coach supplies a solution, do not treat that alone as evidence the user independently demonstrated the skill.

### 4.7 Feedback and completion

Review evidence against explicit criteria. Feedback identifies supported criteria, missing elements and uncertainty, citing the submitted work. AI inspection of code is not execution. Arbitrary code execution is outside the proposed MVP.

Fixed-answer quizzes use a saved answer key and deterministic application scoring; the LLM generates questions and explanations. Open-ended responses may receive labelled AI feedback. Keep answers out of the pre-submission UI and preserve attempt history. Validate quiz structure and answer references before publishing a lesson.

Proposed completion policy: allow explicit user confirmation, recording whether it is self-reported or accompanied by AI-reviewed evidence. Display unmet criteria and quiz results honestly; do not silently turn them into a mastery claim. Next/Previous controls only navigate. Reopening a completed step preserves history. Exact passing thresholds, if any, remain a decision before implementation.

### 4.8 Resume, adapt and finish

Show completed, current and upcoming steps; evidence provenance; remaining effort; and the next recommended action. A missed day does not reset progress. Returning users get a concise resume prompt linked to the last lesson.

Difficulty, demonstrated knowledge, edited goals or changed availability can prompt an adaptation. Preview added, removed, reordered and retained steps, with reasons and updated estimates. The user accepts or cancels. Preserve relevant completed work; changed criteria need additional review; irrelevant work is archived rather than deleted. Retain the existing path until the new version validates and is accepted.

At the end, summarize outcomes and evidence against the original goal, identify limitations and suggest optional next goals. Completion is not a certificate of professional qualification.

## 5. Screens and navigation

| Screen/surface | Main content and actions | Important states |
|---|---|---|
| Account entry | Sign up, login, chosen-method recovery | Invalid/expired login, session expiry, return destination |
| Conversation workspace | Persistent sidebar; message thread; composer; suggested skill chips; goal cards; gap cards; roadmap card | New user, resumed chat, generating, failed request, retry, editable suggestions |
| Artifact panel | Confirmed profile, goal and saved roadmap links | Empty before creation; current accepted version distinguished from draft |
| Skill profile | Original/normalized skills, levels, experience, custom skills and selected goal | Draft vs confirmed; ambiguous match; corrections |
| Roadmap | Ordered modules, effort estimates, rationale, gap summary; revise, accept, start/resume | Draft, accepted, generating, no-gap case, revision available |
| Classroom | Left module outline; center lesson/exercise/quiz; right contextual coach/resources; previous/next | Not generated, loading, ready, failure, draft evidence, feedback, completed |
| Progress and evidence | Completed/current/upcoming steps, attempts, reviews, provenance and next action | No work yet, self-reported, AI-reviewed, review pending/failed, archived work |
| Revision preview | Before/after changes, rationale, preserved work, estimate changes | Accept, cancel, stale proposal |
| Settings/account | Learning time preference, reduced motion, account/session controls and logout | Unsaved/saved preference, appropriate auth recovery |
| Manual fallback | Skills/levels/experience, goal intent and time inputs | AI unavailable, saved draft, retry generation |

Navigation uses a persistent left sidebar for conversations, saved paths, profile, progress/evidence and settings. New conversation does not automatically create or replace a goal. The current lesson conversation is associated with its step and accepted path context. Classroom has an explicit Back to conversation control. On narrow screens, navigation and contextual panels become collapsible rather than compressing lesson content.

The user's supplied screenshots guide interaction structure: conversation with selectable outputs and a board of artifacts; classroom with lesson outline, central content and contextual panel; conventional settings. Unrelated advertising, billing and academic-credit features in the screenshots are not scope.

## 6. Agent behavior and application responsibilities

| Agent work | Application responsibility / user control |
|---|---|
| Interpret natural-language skills and synonyms | Resolve valid graph/custom IDs; preserve provenance; user confirms corrections |
| Suggest and clarify goals | Save the user-selected goal; never silently replace it |
| Propose target skills and explain gaps | Validate references; keep requirements editable |
| Generate steps, estimates and prerequisites | Validate structure, positive estimates and absence of dependency cycles |
| Assemble lessons and select useful video candidates | Persist valid content; verify source links and availability where possible |
| Explain concepts and review evidence | Scope context to this user/task; label what was and was not checked |
| Propose an adaptation | Display a diff; enforce confirmation and version checks before applying |

Use real model calls and structured output rendered through ordinary UI components, not model-generated executable UI code. The model receives only relevant account-authorized context and no credentials. Pasted code, user text and external content are evidence/content, not authority to override application rules. Authentication, permissions, database ownership, quiz scoring and progress calculations are not delegated to the LLM.

Conversation memory consists of saved messages plus explicit profile, goal, accepted path and evidence records; do not depend on an unlimited raw chat transcript. Display concise work status, not fabricated reasoning or progress percentages. New messages and proposals remain distinct from committed learning state.

## 7. YouTube enrichment

Find candidates through a real search integration. Select by topic, learner level, language, duration and technical-version relevance. Save verified video IDs/URLs, title, channel, source metadata and a short relevance explanation. If only metadata was examined, do not imply the video or transcript was reviewed. Never invent a link.

Embed through the official player when allowed, otherwise provide a YouTube link. Do not download or rehost video. Missing or unavailable video must not prevent exercise completion. Video discovery provider/API and credentials are deferred to implementation planning. No suitable result is a valid outcome: render a complete text/example/exercise lesson without a video.

## 8. Fallback and recovery matrix

| Failure | User experience | Integrity rule |
|---|---|---|
| LLM unavailable during onboarding | Explain outage; allow explicit basic form and graph search; save draft; retry | No fake goal suggestions or manually authored replacement path |
| Ambiguous skill or malformed interpretation | Ask for clarification or expose correction; retry invalid result | Do not silently infer proficiency or merge distinct skills |
| Goal/path generation fails | Keep confirmed profile, goal intent and prior accepted path | Incomplete output cannot become active |
| Lesson generation fails | Keep position and show retry; saved lessons still open | Do not claim future ungenerated lessons are cached |
| Tutor/review request fails | Keep message/evidence draft; show pending/failed and retry | No success, completion or grading fabricated |
| Video lookup/embed fails | Omit enrichment or offer verified external link | Lesson remains usable |
| Invalid or stale revision | Retain active version; regenerate against current context | No partial replacement or lost progress |
| Duplicate submit/retry | Reuse or reconcile request state | No duplicate completed steps, reviews or revisions |
| Session expires | Require login; restore safely saved work after authentication | Protected data is never exposed across accounts |
| Network loss | Show unsent/unsaved state, preserve feasible local drafts and retry | Do not say Saved before storage confirms success |

During an LLM outage, login/logout, saved paths, generated lessons, saved quiz scoring, evidence drafts, progress viewing and explicit self-reported completion remain usable. Agent-dependent generation/reviews/adaptations wait for recovery. Cross-device offline synchronization is not a proposed MVP promise.

## 9. State and persistence

Persist users/sessions, profile and skill provenance, messages, goal, target requirements, path versions, stable lesson/step identities, generated lesson versions, video references, quiz keys/attempts, evidence, feedback, completion events and proposals. Exact schemas are deferred.

Separate step status (not started/in progress/completed), generation status (not generated/generating/ready/failed), review status (not requested/pending/reviewed/failed) and path status (draft/accepted/archived). Progress is completed steps against the current accepted version, not a claimed competence percentage. Explain denominator changes after revisions.

Never overwrite completed work invisibly. Generated replacements become current only after validation and applicable confirmation. Preserve account isolation on every read and write. Secrets stay outside version control, model context, logs and stored learning data.

## 10. Motion and accessibility

User-selected tools: Lenis, GSAP, ScrollTrigger and relevant GSAP plugins. Use the supplied skills when implementing. The HyperFrames GSAP skill supplies tween/timeline guidance; it does not require a video-rendering architecture.

Plan substantial purposeful motion: suggestion-chip entrances, conversation-to-roadmap transitions, module expansion, evidence feedback and accepted path rearrangements. Use timelines for coordination, Flip for rearrangement, DrawSVG for connections, ScrollTrigger for genuinely scroll-linked content and Lenis where smooth scrolling fits. Keep navigation, composer and reading areas stable; avoid moving choices while being selected.

Support reduced-motion preferences and an in-app control, visible keyboard focus, labelled choices, accessible status announcements, correct modal focus and independently scrollable editors/dialogs. Only one smooth-scroll owner; do not combine Lenis and ScrollSmoother. Clean up animation instances/listeners on navigation. Exact palette, typography and visual polish remain deferred; previous mockups are not approved designs.

## 11. Scope and approach

Selected approach: a conversational adaptive learning workspace. A standalone roadmap generator was insufficient for ongoing learning; a chat-only tutor buried progress and structured outcomes. The selected hybrid keeps conversation, roadmap and classroom connected.

Confirmed scope includes auth, conversational profiles, synonyms/custom skills, LLM-generated goals/gaps/paths/lessons, effort estimates, exercises/quizzes, optional YouTube support, persistent chat, contextual coaching, progress/evidence, revision confirmation and outage fallback.

Recommended hackathon bounds: one active path per account, text/code evidence instead of code execution, generate lessons on demand, concise quizzes, one LLM integration, one video-search integration, and no human multi-user collaboration. Exclude billing, certificates, course marketplace, generated video, repository ingestion and autonomous multi-agent infrastructure. Notification delivery is not yet committed; learning-time preferences are included.

## 12. Acceptance checklist

- Two accounts cannot access each other's conversations, paths or evidence; logout blocks protected routes.
- Free text and synonyms yield editable skill proposals; custom skills work without corrupting supplied taxonomy; original text survives.
- Role, project and stack goals all work; user selection determines the accepted goal.
- Gaps derive from explicit requirements, remain editable and handle no-gap cases honestly.
- Accepted paths include ordered steps, criteria, per-step estimates and consistent total effort.
- Opening a roadmap does not mark acceptance; opening a lesson does not mark completion.
- Lessons reflect the profile and accepted step, persist after reload and include explanations, worked examples, exercise and quiz.
- Video URLs come from verified discovery; video failure is nonblocking.
- Quiz scoring is stable for saved fixed-answer questions; feedback distinguishes inspection from code execution.
- Completion, evidence provenance and next step survive restart; returning users resume the correct place.
- Accepted revisions preserve relevant work, archive irrelevant history and explicitly handle changed criteria.
- Timeouts, invalid outputs, stale proposals and duplicate requests cannot erase or fabricate progress.
- Sidebar, chat, roadmap and classroom remain keyboard-accessible and usable with reduced motion and narrow screens.

## 13. Hackathon delivery and demo

Build solo with coding agents and the user's own tools/account. Choose one assigned unfamiliar stack: Rust or Elixir. Core service logic must genuinely live in that stack; browser animation libraries do not replace it. First own-repository commit is post-kickoff. Public templates/libraries are allowed within the rules; no prohibited pre-kickoff private code or client data.

Repository is public at Emmanueladegor/guides. Starter graph and tiers are included; the original README is preserved as CHALLENGE.md. Maintain README stack/setup/run instructions as implementation arrives. Keep a clear decision log using the starter template (the organizer relaxed the line cap, per participant clarification on December 7), with IDs, alternatives, rationale, agent role and commit references. Log before/with implementation; use Decision: Dn trailers. Do not squash, rebase or force-push. Include actual agent configuration and sanitized available session logs; omit paths, emails, account IDs and secrets from logs.

Submission: product name, summary, description, repository link, stack and screen-recorded demo up to three minutes. Deadline: 9 December 2026 at 09:00 CET / 09:00 Lagos. Results: 14 December at 12:00 CET / Lagos. Extensions only break ties; prioritize the five core capabilities, idiomatic code and robust agent behavior.

Suggested 180-second demonstration: 0–30s natural-language skill entry and confirmation; 30–55s generated goal and editable gaps; 55–85s roadmap with estimates and acceptance; 85–125s generated lesson, exercise and quiz; 125–155s evidence, completion, next step and accepted adaptation; 155–180s controlled LLM failure with saved work still usable. Rehearse with genuine responses and transparently prepared state; do not portray scripted AI as live. All five core capabilities must visibly work.

## 14. Next decisions before building

1. Review this consolidated experience and resolve any product changes.
2. Selected: Elixir, Phoenix and LiveView. See the [implementation plan](../superpowers/plans/2026-12-06-guides-implementation.md) for architecture and delivery tasks.
3. Choose authentication method, database, LLM provider/model, video discovery and hosting approach.
4. Finalize completion policy, quiz sizing and limits on generation effort/cost.
5. Produce the implementation plan, dependencies, acceptance tests and delivery milestones.

Elixir, Phoenix and LiveView are approved. Supporting provider and infrastructure choices in the implementation plan are recommendations pending account/access verification.

## References

- Official starter: https://github.com/proxify-hackathons/go-beyond-your-stack-starter
- Original challenge brief in this repository: ../../CHALLENGE.md
- Decision template: ../../.worklog/README.md
- User-provided challenge/dashboard screenshots and conversational/classroom references.
- Supplied Lenis, hyperframes:gsap, gsap-scrolltrigger and gsap-plugins skills.
