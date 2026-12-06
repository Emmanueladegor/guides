# Gu!des: guided entry and focused learning

Status: first offline implementation in v0.19.0; the design below also records later AI enhancements.
Date: 6 December 2026. Supersedes dashboard-first entry and duplicated navigation in the earlier plan. Preserve all five hackathon capabilities, Elixir/Phoenix/LiveView, account isolation, history, and the approved purple/green/orange palette.

## Problem and outcome

A developer arrives with skills and an aspiration, not a desire to configure a dashboard. Current entry exposes conversation, profile, goals, gaps, pace, board and progress simultaneously, often repeating these in the right panel. It asks users to understand the system before receiving value. Success is a confirmed personal path with a clear first step, then a focused learning session.

The current Explore the workspace link is a #product-tour anchor. Its behavior is deliberate but its label promises entry. Replace the primary entry with Build my learning path; label the optional scrolling link See how it works. Returning users see Continue your setup or Continue learning according to saved state.

## Research and application

- [NN/g progressive disclosure](https://www.nngroup.com/articles/progressive-disclosure/): prioritize frequent actions and defer secondary options. Application: no board or full navigation in onboarding; no persistent secondary rail in learning.
- [GOV.UK question pages](https://design-system.service.gov.uk/patterns/question-pages/): focus each step on one question with concise supporting text. Application: one question, editable choices and one Next button per step.
- [GOV.UK check answers](https://design-system.service.gov.uk/patterns/check-answers/): allow review and correction before commitment. Application: confirm interpreted skills, goal and pace before recommending; accept a path explicitly.
- [W3C modal dialog pattern](https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/): contain focus, support Escape, provide a close control and restore focus to the opener. Application: accessible guided panel, full-screen on mobile, dismissible without discarding saved work.

These sources inform the design; they do not establish usability of Gu!des. Validate with the user and observed task completion.

## Journey and exact interaction

1. Landing: one primary CTA, Build my learning path. A sticky floating guide button offers Start my path and a short dismissible invitation, What would you like to learn? Do not auto-open a modal or repeatedly pulse. Existing drafts change this to Continue my setup.
2. Skills: the same panel asks What have you worked with so far? Free text plus optional chips; allow Just starting. Preserve original wording. Known aliases can resolve locally; unfamiliar wording stays custom or prompts clarification. Never infer proficiency from years alone.
3. Quick skill follow-up: ask only missing information. Offer familiarity levels per suggested skill and a short experience question with optional project context. Batch compact confirmations rather than forcing a long questionnaire. Include I am not sure. Interpretations remain editable.
4. Goal: What would you like to achieve? Three choices: A role, A project, A new stack, plus free text. Ask one relevant follow-up: which role; what the project must do; or which stack and why. Known answers are not re-requested.
5. Pace: brief session duration and available days, one at a time. Explain that these shape estimates, not a deadline promise.
6. Review: concise skills/levels, experience, goal and pace, each with Change. Show gaps and transferable skills in expandable detail. Users may add/remove requirements grounded initially in skills.json. This preserves visible gap analysis without another permanent menu destination.
7. Recommendations: show one primary card, labelled #1 Recommended, with outcome, why it fits, missing skills covered, effort estimate and first lesson. Offer at most two alternatives behind See other options. Ranking requires a reason, not an invented accuracy score.
8. Decision: Use this path accepts explicitly; Adjust this asks what should change (scope, difficulty, pace, approach). Show another keeps answers and requests an alternative; it does not silently accept or reset. Permit Edit my answers at any point. Bound the loop with helpful clarification if repeated alternatives do not fit.
9. Learning: accepted path opens a focused classroom. The main content is the current lesson, example, exercise and next action. Lesson outline remains left; contextual guide opens on demand. Progress comes from saved completion evidence, not chat activity or time watched.
10. Return: incomplete setup resumes at the last saved question; accepted path resumes the unfinished lesson. Changed skills/goals generate a reviewed revision and preserve past evidence. No automatic overwrite of an accepted path.

## Persistence contract

Signed-in step responses are saved to an account-scoped onboarding draft with stage and version. Debounced edits show Saving, then Saved only after server acknowledgment; Next awaits persistence. Failures show Not saved with retry and retain input. Reconnect reloads acknowledged state. Stale tabs cannot silently overwrite later answers.

Visitors may explore initial questions as a temporary browser draft. State clearly Saved on this browser only. Before durable cross-device saving or accepting a path, ask them to sign in/create an account and transfer the draft explicitly to that account. Never show one user's draft after logout or silently attach it to another account. Browser storage is not a guarantee after clearing data. Verify reload, logout/sign-in, close/reopen, expired session and failed save separately.

## Reduced navigation

Before acceptance: guided setup only, no empty learning board.
After acceptance: collapsible left navigation with Learn, My path, Progress. Account menu contains Settings and logout. My path contains Edit my plan (skills, goal, gaps, pace). The guide is a contextual button with conversation history on demand. Preserve deep links to existing capabilities but remove duplicated entry points. No horizontal replacement navigation.

## Authentication

One login form: email, password, show password, Log in. Below: Forgot password and Create account. Optional email-link sign-in lives behind a secondary choice, rather than a second full form.
Registration must support the matching email/password flow with confirmation, validation, password-manager autofill and return to setup. Forgot password needs a real expiring one-use recovery flow with generic responses and rate limiting; do not relabel an unrelated link as recovery.
Google login is desired, but not currently implemented/configured. Add real OAuth callback handling, state/CSRF protections and deliberate account-linking rules; never auto-link solely on an untrusted email. Do not show a working-looking Google button until configuration and integration tests exist. Provider client credentials/redirect registration remain an external dependency.
Use the same violet actions, warm neutral surfaces and citrus accents as the app. Replace the blue auth story panel with restrained decorative SVG paths/nodes; decorative SVGs are hidden from assistive technology. One compact form; error states never obscure fields.

## Motion

Floating launcher has one invitation reveal, then rests. GSAP moves the current question out and the next into the same panel, approximately 180–250ms; transfer focus to the new heading/input. One short Next-button emphasis when input becomes valid, not continuous flashing. Keep primary action in a stable position. Show progress as Skills / Goal / Your path rather than an inaccurate fixed question count.
Lenis remains a single owner on scrollable marketing surfaces; modal/form scrolling stays native and is excluded from page smoothing. Auth submits do not wait for animations. All GSAP hooks clean up on LiveView replacement/destruction; OS reduced-motion skips decorative movement. Avoid scroll effects that interfere with password managers or mobile keyboards.

## LLM boundary and offline testing

Do not connect yet. Build and verify the guided state machine, saving, navigation, accessibility and explicit path acceptance without model calls. Local taxonomy matching and labelled example recommendations make interaction testing possible; they must not be presented as personalized AI results.
The LLM later interprets ambiguous skills, asks relevant follow-ups, proposes goals, explains gaps and produces structured path alternatives. Application code enforces identity, graph validity, estimates, persistence and acceptance. Use saved input versions to reject stale model output, deduplicate requests, cache accepted results and bound retries. A failure preserves answers and offers Retry or Continue manually. Never loop paid calls because an animation rerendered.

## Delivery and evidence

1. Implement durable guided setup and corrected CTA semantics; test next/back/close/reload and account isolation.
2. Add honest offline recommendations and acceptance leading into the classroom; simplify primary navigation.
3. Unify auth presentation and implement password signup/recovery. Google is a separately verified integration, not a mock feature.
4. Test desktop/mobile, keyboard-only, focus restoration, mobile keyboard, reduced motion, contrast, error/reconnect and stale-tab behavior. Observe a learner reaching and resuming the first lesson without coaching; record friction rather than declaring seamlessness from a test count.
5. Only then enable a small budgeted real-model test set and rehearse the final screen recording under three minutes: profile, editable gaps, timed path, persisted progress, useful agent behavior and failed-call recovery.

## Implemented scope and remaining work

The floating landing action opens an authenticated, focused setup page. This is a page, not a modal; its close action leaves a resume launcher. Sign-in comes first so “saved” means durable account storage, including after logout. Anonymous drafts and a true overlay are not implemented.

Skills support local aliases and custom names. A shared familiarity choice is explicit; individual levels remain editable in the profile. Offline users specify target skills; the draft allocates 60 minutes of practice per gap at intermediate level, clearly labelled as a practice budget rather than mastery. Review, correction, alternate focus and explicit acceptance are implemented. LLM inference, generated lessons and ranked alternatives remain disconnected.

Main navigation is Learn / My path / Progress with editing tools collapsed. The duplicate board is hidden until requested. Login uses one email/password form with optional email-link recovery, branded SVG motion and soft fields. Registration still verifies email before setting a password. Google OAuth awaits real configuration and is not presented as working.

Verification: desktop and mobile browser checks covered login, guided questions, saved resume, path acceptance, classroom and sidebar layout. The mobile sidebar contrast regression was corrected. Final review found stale setup could overwrite newer settings; baseline version checks now require explicit replacement. Planning returns its exact transaction snapshot rather than reloading a potentially newer version. Automated coverage includes isolation, stale writes, explicit acceptance, motion lifecycle and reduced motion. This is not a full accessibility certification.
