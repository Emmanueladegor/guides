# Gu!des

A learning workspace that turns a developer's existing experience and a role, project or stack goal into a reviewed learning path.

**Assigned stack:** Elixir, Phoenix LiveView, Ecto and PostgreSQL, built for the far-distance challenge. Elixir owns profiles, gap analysis, paths, progress, validation and LLM orchestration. JavaScript handles browser interaction, motion and local CV text extraction.

Start on `/`, choose **Build my learning path**, and sign in. The guided setup at `/start` collects skills, experience, goal and study pace. Review proposed skills and requirements, then accept a path to open its classroom. **Continue my learning** appears in the account dropdown only when an accepted path exists. `/continue` resumes accepted learning or unfinished setup.

## Five core capabilities

| Capability | What works in Gu!des | Where to verify |
| --- | --- | --- |
| Skill profile | Stores reviewed skills, proficiency levels, experience and a role, project or stack goal. Unknown proficiency stays unknown. | `/start`, workspace Skill profile; `profiles_test.exs`, `journey_discovery_test.exs` |
| Gap analysis | Starts from the imported `skills.json` catalogue, permits custom skills, and compares confirmed current levels with goal requirements. Shows missing, below-target, unconfirmed and covered-by-self-report states with reasons. | Guided path review, `/gaps`, roadmap; `goals_test.exs` |
| Learning path | AI proposes goal-specific requirements, order, outcomes, completion criteria and effort. Learners review and accept the path. Lessons include explanations, examples, practice and knowledge checks. | `/roadmap`, `/learn/...`; `ai_journey_test.exs`, `lessons_test.exs` |
| Progress check | Shows completed steps, remaining effort and what comes next. Completion is explicitly self-reported and can be reopened. Accepted revisions preserve evidence; changed criteria require fresh completion. | `/progress`, roadmap, classroom; `progress_test.exs`, `learning_test.exs` |
| Agent feature: an LLM doing real work in the service | OpenAI extracts proposed skills from experience, proposes a path for the learner's goal, and generates lessons with exercises and quizzes. These are live provider operations when enabled, not a fixed course script. Elixir validates the response, checks ownership and context, and saves usable results. | `/start` and classroom; `openai_provider_test.exs`, `ai_failure_test.exs` |

Using AI tools is not evidence of AI engineering or deployment proficiency. Proposed skills require review; a completed path does not silently raise profile levels. Paths are generated for the chosen goal and are not required to contain RAG or any other fixed topic. The starter taxonomy supplies skill identity, not prerequisite ordering.

## Added features

- **Transferable-skills explanations:** generated lessons connect confirmed existing skills to new concepts and explain what still needs learning. Source-skill references are validated.
- **Short activities and resuming after a missed day:** activities use the saved session length, defaulting to 20 minutes. Timed actions add up to the timebox and include a stopping point and return instruction. Saved work survives missed days; estimates are effort guidance, not calendar deadlines or promises of mastery.
- **Optional CV input:** text PDF/TXT extraction runs in the browser. The source file is not uploaded. Email addresses, phone numbers and URLs are filtered before extracted text is sent for AI skill discovery, with server-side filtering too. Intake limits are 2 MB, 10 pages and 100,000 UTF-8 bytes. AI discovery also has a smaller 32,000-byte total request limit, including prompts and the skill catalogue, so some accepted documents must be shortened before AI analysis; oversized, scanned, encrypted and unsupported files receive an error. Review and edit proposed skill chips before confirming.
- **Saved setup and navigation:** autosave, a stable saving spinner, confirmed saved state, explicit save/disconnection errors, retained answers when going back, and completed setup markers. Saved status follows a server acknowledgement of the latest field values.
- **Visible skill comparisons and route maps:** current and required levels, gap labels, confirmed foundation, completed checks, current step, upcoming steps and a goal flag. The map updates with completion and reopening.
- **Practice history and feedback:** save exercises, questions and quiz attempts; filter saved work and restore an exercise as a new draft. Submitted quiz choices show red crosses or green checks with explanations. Scores do not automatically complete lessons.
- **Path revisions:** review and accept changes to effort or criteria without deleting earlier work. Unchanged completion criteria can retain completion; changed criteria do not.
- **Study pace and progress reports:** choose session length and study days, see remaining-effort estimates, and copy a progress report without raw saved answers.
- **Supplementary videos:** a small curated catalogue supplies real YouTube embeds for matching topics. Other lessons show an honest no-video state. There is no live YouTube search or generated video URL.
- **Responsive interface:** light/dark display, compact navigation, GSAP route and question transitions, Lenis scrolling and reduced-motion support. The recording uses actual application screens; video editing is not a service capability.
- **Accounts and durable learning:** authenticated, account-scoped data; database-backed AI jobs, context-aware reuse and persisted lessons; previous paths and evidence remain accessible.

## Why some skills are labelled Inferred

**Inferred** means the model suggested a skill from the context of your experience, rather than something you explicitly named. For example, “I built a React site” may suggest JavaScript as a supporting skill. The label makes that assumption visible so you can keep it, remove it or correct the profile before confirming.

An inferred skill is not a verified ability or a proficiency score. The validator sets its proposed level to **unknown**, even if the model returns a stronger rating. Keeping the skill does not establish how well you know it; individual levels still need your review. Unknown levels remain unconfirmed in the gap analysis, rather than being counted as covered.

This matters when someone uses AI tools at work: that alone is not evidence that they can build, evaluate or deploy AI systems. Learning goals are also kept separate from existing skills. The path should reflect the goal and the reviewed profile, without treating suggestions as proof of expertise. See the [inference and goal-separation tests](test/guides/ai_journey_test.exs).

## AI setup and failure handling

**AI is disabled by default.** To enable real generation, run `./scripts/start-openai` and enter the key at its hidden prompt. The launcher configures `AI_PROVIDER=openai`, `OPENAI_API_KEY` and `LLM_MODEL`. Keys are never entered into the app UI or committed. See [OpenAI setup](docs/release/openai-setup.md) for the supported model, request limits, database-wide testing allowance and environment configuration.

The model's work changes the result: different experience and goals produce different proposed requirements and teaching content. Learners review skill and path proposals; generated lessons are saved for reuse. Quiz answer keys remain server-side until submission. Quiz scoring is deterministic Elixir logic against the saved answer key, not an LLM grading claim. The app does not execute generated code or independently certify the teaching content.

Missing configuration, exhausted allowance, invalid output, provider failures and timeouts produce explicit messages while retaining saved inputs. Retryable failures have bounded retries. Learners can review typed skills without AI and build requirements through the manual goal tools. Accepted paths retain their practice briefs and saved work if lesson generation is unavailable. The app never substitutes fake AI success. See [failure tests](test/guides/ai_failure_test.exs) and [end-to-end testing](docs/qa/2026-12-07-end-to-end.md).

**Limits:** the lesson companion saves questions but does not answer them. Exercises are saved, not executed or AI-graded. Completion is self-reported. Curated videos are optional; live video discovery is not connected. CV extraction cannot read scanned or password-protected PDFs or DOCX. Unsaved classroom drafts persist only while the classroom stays open; save before refreshing or leaving. Changing study pace does not rewrite an existing generated activity's timing.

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

### Try the full flow

1. Open `/`, choose **Build my learning path**, and create/sign into a test account. For local email confirmation, use `/dev/mailbox`; no mail is sent externally in development.
2. Type an actual project or tools you have used. Ask for skill discovery, review the suggestions, and confirm them. CV upload is optional.
3. Supply experience and a role, project or new-stack goal. Review the AI proposal and its gap explanations. Choose study pace, review current versus required skills, and explicitly accept the path.
4. Open a generated lesson, read the skill connections, do a short activity, save a practice note and submit quiz answers. Check both incorrect and correct feedback.
5. Mark a step complete as self-reported progress. Review what comes next, reload, and confirm saved work remains. Reopen a step or accept a revision with changed criteria and check that history remains.
6. In a separate test instance with AI disabled, verify the failure message and manual route. Do not run enabled and disabled workers against the same database. Follow the [failure test guide](docs/release/demo-script.md).

Local development captures mail at `/dev/mailbox`. Mailbox and dashboard routes are not enabled in production. No hosted deployment or real mail delivery has been verified. Production configuration is described in the [deployment handoff](docs/release/deployment.md). Local signing keys change on restart unless configured, so signing in again may be necessary.

### Local browser reload

Automatic browser refresh is off by default because the embedded preview browser had an observer error around Phoenix's hidden reload iframe. Refresh manually after edits. `GUIDES_BROWSER_RELOAD=1 mix phx.server` enables browser reload for development. See [verification notes](docs/qa-checklist.md).

## Automated checks

The release suite passed **229 Elixir tests** (unit, database integration and LiveView interaction tests) and **25 JavaScript unit tests**. Tests cover response validation, account isolation, saved progress, revised completion criteria and AI failure recovery. Live OpenAI walkthroughs are recorded separately; passing mocked provider tests does not prove a live service is available.

[GitHub Actions](https://github.com/Emmanueladegor/guides/actions/workflows/ci.yml) runs the checks on pushes and pull requests using an isolated PostgreSQL 17 service. CI receives no OpenAI key. It also checks formatting without modifying source, tests the startup launcher with fake credentials, and validates decision trailers against full Git history.

```sh
mix precommit
node --test assets/test/*.test.mjs
mix assets.build
python3 scripts/check_worklog.py
python3 -m unittest discover -s scripts/tests
```

Automated provider tests use controlled fixtures; they do not claim to be live network calls. Live provider walkthroughs and the controlled missing-key recording are separate evidence. `GET /health` checks that the web process responds, not external-provider availability.

## Product and delivery references

- [Product plan](docs/product/product-plan.md)
- [Implementation plan](docs/superpowers/plans/2026-12-06-guides-implementation.md)
- [Decision log](.worklog/README.md)
- [Coding-agent configuration](AGENTS.md)
- [Original challenge README](CHALLENGE.md)
- [Original skill graph](skills.json)
- [Assigned stack tiers](STACK_TIERS.md)

- [Historical development notes](docs/release/development-history.md)
- [Starter-kit audit](docs/release/starter-kit-audit-2026-12-07.md)
- [Demo coverage and review status](docs/release/demo-script.md)

The submission code is delivered on `main`, preserving the implementation commits and decision trailers without squashing or rewriting history. Never include secrets, personal account identities or unsanitized agent logs in submission artifacts.

### Agent session evidence

[Selected native session excerpts](docs/agent/session-excerpts.md) contain selected technical Codex responses. Participant direction is summarized in the work log. They are a privacy-reviewed selection, not the full transcript. The [work log](.worklog/README.md) links decisions to implementation history and discloses historical omissions.
