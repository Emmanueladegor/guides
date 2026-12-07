# Gu!des

A conversational adaptive learning workspace for developers working toward a role, project or new stack.

**Stack:** Elixir, Phoenix, LiveView, Ecto and PostgreSQL. Built for Proxify’s far-distance challenge.

## Current version: 0.28.0 AI-led goal-to-roadmap journey

Start at `/start` after signing in: short skills, experience, goal and rhythm questions save to your account; review the answers, build a local practice path, then explicitly accept it to open the classroom. `/continue` resumes accepted learning or setup. The main menu is Learn, My path and Progress; editing tools live under Edit my plan.

Registration, local email confirmation/login, logout, animated auth, durable discovery requests, a conversation workspace, taxonomy search, custom skills, editable proficiency and confirmed profiles are implemented. Saved messages and profiles survive reload. An opt-in authored sample roadmap, saved classroom, progress history and path revisions are also implemented. The guided journey can propose current skills and roadmap requirements with AI. Gap analysis compares confirmed skills; accepted paths open saved AI lessons.

**AI is disabled by default.** Setting `AI_PROVIDER=openai` with a locally configured API key and model enables skill discovery, roadmap proposals and lesson generation. Keys alone do not enable it. Proposals require learner review and path acceptance. Fake providers run only in tests. Live tutoring and video discovery remain pending.

## Run locally

Requirements: Elixir 1.20 / Erlang OTP 29 and PostgreSQL 17 (the versions tested during development). Dependencies are pinned in `mix.lock`.

On macOS with Homebrew:

```sh
brew install elixir postgresql@17
brew services start postgresql@17
mix local.hex --force
mix local.rebar --force
npm ci --prefix assets
mix setup
mix phx.server
```

Open http://localhost:4000. Local PostgreSQL defaults to the current operating-system user, no password, and localhost. Override `PGUSER`, `PGPASSWORD` and `PGHOST` in your shell if needed. Never commit environment values. `.env.example` describes configuration; the app does not automatically load `.env` files.

### Test the preview

1. Open `/users/register` and enter a test email address.
2. Open http://localhost:4000/dev/mailbox in another tab. Local development captures mail here instead of sending it externally.
3. Follow the confirmation link and confirm the account.
4. Open `/workspace`, send a message and observe the explicit AI-disabled fallback.
5. Search for a taxonomy skill or enter a custom skill, choose its level, add experience/goal intent and confirm the profile.
6. Reload: the saved profile and recent message history should remain. Unsaved profile edits are labelled.
7. Test your device’s reduced-motion preference on login/signup; then try account settings and logout.
8. Revisit `/workspace` after logout: it must redirect to login.

Development mailbox and dashboard routes are not enabled in production. No real email provider or hosted deployment has been configured yet. Production requires database credentials, `SECRET_KEY_BASE`, host settings, `MAIL_FROM` and `RESEND_API_KEY`; the Resend delivery adapter is configured but has not sent real mail. Local signing keys change on restart unless configured, so you may need to log in again.

## Automated checks

```sh
mix test
node --test assets/test/*.test.mjs
mix format --check-formatted
mix compile --warnings-as-errors
mix assets.build
```

`GET /health` returns `{"status":"ok"}`. It confirms the web process responds, not external-provider availability.

## Product and delivery references

- [Product plan](docs/product/product-plan.md)
- [Implementation plan](docs/superpowers/plans/2026-12-06-guides-implementation.md)
- [Decision log](.worklog/README.md)
- [Coding-agent configuration](AGENTS.md)
- [Original challenge README](CHALLENGE.md)
- [Original skill graph](skills.json)
- [Assigned stack tiers](STACK_TIERS.md)

Work is delivered in normal commits on `feat/learning-workspace`; history is not squashed or rewritten. Never include secrets, personal account identities or unsanitized agent logs in submission artifacts.

### Frontend dependencies
Run `npm ci --prefix assets` before `mix assets.build`. Auth uses GSAP and Lenis with reduced-motion support. Desktop (1440px) and mobile (390px) layouts, scroll-linked motion, manual reduced-motion switching, auth navigation and local email signup were browser-tested. Live OS preference switching remains untested; the embedded-browser reload-frame workaround is documented below. See [verification notes](docs/qa-checklist.md).

### Roadmap preview (v0.3)
Open `/roadmap` after login, choose **Explore sample path**, review the steps and effort, then accept explicitly. This is labelled authored preview content; AI remains disconnected. Continue into the saved classroom and progress screens after accepting.

### Classroom preview (v0.4)
Accept the sample path, then open its classroom. Read the authored explanations/examples, save an exercise, answer the quiz, and save a coach question. Lessons and attempts survive reload; correct answers are revealed only after submission. AI review/tutoring and video discovery remain disconnected.

### Progress and display modes (v0.5)
Mark a classroom step complete explicitly, then open `/progress` to see what is done, remaining effort and the next step. Reopen a step to retain its history while removing its completion. The roadmap resumes your last unfinished lesson.

On `/roadmap`, **Preview a shorter sample** creates a draft revision. Review its changes and accept to activate it; completion evidence stays in history, and changed criteria require a fresh completion. The sample shortening control is for testing revision behavior, not an AI recommendation.

Use the workspace header to select Light, Dark or System, and Reduce motion. Preferences persist locally. GSAP/ScrollTrigger and Lenis are managed through LiveView hooks with cleanup. Photography provenance and design references are in [design references](docs/design-references.md).

Release checks: 176 Elixir tests and 9 JavaScript tests pass, assets build, and desktop/mobile captures were reviewed. See [verification notes](docs/qa-checklist.md) for browser coverage and remaining limits.

### Conversation workspace (v0.6)
`/workspace` now keeps navigation on the left, conversation and composer in the center, and a saved learning board on the right. Switch to Skill profile to edit; switching panels preserves unsaved drafts. On mobile, use Conversation, Learning board and Skill profile to switch views. `/workspace?panel=profile` opens the editor directly.

The board shows confirmed goal intent, skills, sample path and current progress. It does not substitute authored goals or gaps for AI generation. AI stays disconnected.

### Local browser reload
Server code reload remains active. Automatic browser refresh is off by default because the embedded preview browser emits an observer error around Phoenix's hidden live-reload iframe. Refresh manually after edits. Developers who want Phoenix browser live reload can start with `GUIDES_BROWSER_RELOAD=1 mix phx.server`; the embedded-browser error may return. This development workaround does not alter production behavior or suppress console errors. See the diagnostic evidence in `docs/qa-checklist.md`.

### Goals → gaps → roadmap (v0.7)
Open `/goals` (or **Goals & gaps** in the workspace). Save a role, project or stack goal, then add graph-backed or custom requirements with a target level, completion criteria and your time estimate. `/gaps` compares them with your confirmed profile and shows missing, below-target, unconfirmed or covered-by-self-report status.

**Review manual roadmap** creates a labelled draft from uncovered requirements in the order shown. Accept it explicitly to select it; previous paths and progress remain available under Saved roadmaps. The manual classroom contains your practice brief and saved-work controls; AI lessons and quizzes are not invented. Updating a goal clears its requirements for review without deleting earlier roadmaps.

Theme controls now use sun, moon and system icons with accessible labels. Run `mix ecto.migrate` after pulling this version, then refresh the browser.

### Learning pace (v0.8)
Open `/learning-settings` or **Learning pace** in the sidebar. Save minutes per session (5–180) and study days per week (1–7). The initial 20-minute/3-day values are suggestions until saved. Roadmap estimates cover the whole path; Progress estimates cover unfinished steps only. Estimates assume one session per study day and are not finish-date promises. Changing pace preserves all learning history; live AI remains disconnected.

After pulling, run `mix ecto.migrate` and `mix assets.build`, then refresh the browser.

### Workspace experience (v0.9)
Study rhythm now moves through minutes, study days and a review step before saving. Back retains your entries. With JavaScript unavailable, the ordinary form remains visible. Use the sidebar button to switch between expanded labels and a compact icon rail; your choice persists in this browser. The classroom keeps its outline, central practice content and companion panel, with more reading space and softer fields. Motion reduction skips the GSAP step entrance. Live AI remains disconnected.

### Resume and classroom orientation (v0.10)
The Learning board offers **Resume learning** for unfinished accepted paths and displays the saved goal. Classroom shows your lesson number, completed outline steps and self-reported completion count. **Learn / Practice / Knowledge check / Finish** shortcuts move to the relevant section; quiz navigation appears only when the lesson contains a quiz. Completing/reopening updates the outline immediately and preserves history.

### Classroom drafts and saved work (v0.11)
Exercise and question drafts stay with their lesson while you switch lessons inside the open classroom. **Save exercise / Save question** persists them; leaving or refreshing does not preserve unsaved drafts. Expand **Read saved work** to inspect history. **Use as a new draft** restores a saved exercise into an empty editor, without changing the original or overwriting current text. The learning board offers a progress review when every step is complete. LLM integration and testing remain last.

### Softer surfaces (v0.11.1)
Text fields use soft shadows without colored borders. Blue accents are quieter. Navigation stays on the left at every size; mobile starts with a compact rail and expands over the content.

### Saved-work filters (v0.12)
In the classroom companion, use **All / Exercises / Questions / Activity** to find earlier work. New saves respect your selected filter. Switching lessons resets to All and shows only that lesson’s history. These controls do not change completion or send anything to AI.

### Manual path revision (v0.13)

Open an accepted manual roadmap and choose **Adjust this path**. Edit estimated minutes or completion criteria, review the proposed version, then explicitly accept it. Unchanged criteria retain completion; changed criteria require fresh completion while earlier evidence remains available. Progress history displays lesson titles.

### Release preparation (v0.14)

Phoenix release and migration scripts are included. See the [deployment handoff](docs/release/deployment.md) and [non-LLM delivery status](docs/release/non-llm-status.md). Hosting, real email verification and live AI remain pending. Local mail still goes to the development mailbox.

### Consistent learning navigation (v0.15)

The workspace, goals, path and progress share one grouped left menu. Display controls sit in the header beside a compact account menu. Accepted roadmaps show the next lesson and completion status immediately; draft revisions do not display accepted-path progress. Mobile navigation expands over the page and keeps preferences reachable.

### Connect OpenAI skill discovery (v0.16)

See [OpenAI setup](docs/release/openai-setup.md). The local launcher pins the capped test model and asks for a hidden API key without writing the key to disk. Existing manual learning paths and sample lessons remain available.

### Public landing and welcome (v0.17)

The homepage introduces Gu!des before account entry, with an interactive illustrative tour of conversation, roadmap, classroom and progress. Visitors can create an account; signed-in users see a welcome and return to their workspace. GSAP animates the hero, product frame and screen changes through the existing Lenis owner. Display controls are sun/moon only; device reduced-motion preferences remain supported without an on-screen toggle.

### AI-guided journey (v0.20)

Start at `/start`: enter existing skills, ask AI to identify them, review and use suggestions, then supply your goal. Ask for a roadmap proposal, review its requirements, estimates and completion criteria, and set your study rhythm. Accept the resulting path before entering the classroom. AI lessons are generated on opening and saved for reuse; exercises and server-graded quizzes persist. If generation fails, saved answers and the manual practice brief remain available with an explicit retry.

AI never treats a proposed skill as confirmed without your action. Changing the learning context invalidates stale proposals. The shared $5 test guard reserves $0.05 per attempt, including failures; cached responses and saved lessons avoid repeat calls. See the setup guide for limitations. Historical version notes above describe those releases, not current AI availability.

### Conversational setup (v0.22)

Run `npm ci --prefix assets` and `mix assets.build`, then refresh `/start`. The build includes a same-origin PDF.js worker. Skills can be typed or extracted from a text PDF/TXT CV (2 MB, 10 pages maximum). Text extraction happens on the device. Choosing a CV requests AI skill extraction directly; the browser filters phone numbers, emails and URLs before transmission, and the server filters again before storing/sending the text. Up to 16,000 UTF-8 bytes of extracted text are accepted without truncation; longer CVs receive an explicit error. Review the resulting skill chips, remove any with ×, or add custom skills. Edits persist across reloads and make no AI calls. Confirm the reviewed list to continue. Typed skill lists also have a no-AI review option. Scanned/password-protected PDFs and DOCX are not supported; paste text instead. The source file is not uploaded. Saved answer text and AI requests follow existing account persistence.

Single choices save and advance; Back and reload retain the current question. Setup shares the app’s Lenis owner, driven by the GSAP ticker. GSAP timelines coordinate directional questions and staggered choices; Flip animates skill-chip reflow. The map advances between Skills, Goal and Path rather than redrawing after every answer. Touch and nested text controls retain native scrolling; reduced motion disables smoothing and animated transitions. Local typing examples make no model requests. Pending extraction and editable results replace the input screen instead of appearing below it. AI discovery still requires explicit review; the shared $5 cap is unchanged.

### Skill comparison and progress tools (v0.27)

The guided path review, roadmap and goals screen show current versus required proficiency, gap status and starter-graph IDs versus custom skills. Comparison uses the confirmed profile and only appears on a roadmap associated with the current goal. Unknown levels remain unconfirmed. Path completion does not silently raise skill proficiency.

Progress includes a focused-session suggestion using saved study pace and a copyable report of accepted-path progress, criteria and activity counts. Raw saved answers are excluded. Copying, estimates and comparison make no LLM calls. See the [end-to-end test guide](docs/qa/2026-12-07-end-to-end.md).

### Reliability review (v0.28)

Unexpected AI adapter exceptions and invalid return shapes now fail cleanly without leaving requests running. Plain-language recovery messages preserve saved answers. See the [focused Elixir review](docs/release/elixir-review-2026-12-07.md) and [three-minute demo checklist](docs/release/demo-script.md). User acceptance and recording remain pending.

### Transfer explanations and short activities

New AI lessons include relevant connections to the learner's existing skills and a concrete activity sized to their saved session preference (20 minutes if unset). Elixir validates source-skill references and action durations. Activities have a stopping point and return instruction; saved notes never automatically complete a lesson. Existing saved lessons retain their content and timing.

Before committing, run `python3 scripts/check_worklog.py` (Python 3 standard library only). It checks log fields, ordered IDs, commit references and exact trailers outside disclosed historical exceptions. It cannot establish the truth of historical deliberation. See the [starter-kit audit](docs/release/starter-kit-audit-2026-12-07.md) for requirement coverage and remaining submission evidence.
