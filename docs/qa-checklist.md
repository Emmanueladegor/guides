# Verification — 6 December 2026

## Authentication and animation
- Desktop1440x900 and mobile390x844: login/signup rendered, no measured horizontal overflow.
- Local signup → captured confirmation email → confirmation → protected workspace → logout: passed in browser with synthetic test account.
- DrawSVG final dash visible; mobile scroll moved route from0 to about-27px while form controls stayed stable.
- Manual Reduce motion: Lenis classes removed, route/dash inline styles cleared, static artwork visible; preference persisted across login/signup navigation. Turning it off restored smooth scrolling and route movement.
- Fixed review findings: field label contrast, mobile first-viewport branding, Heroicon arrows.
- Gamma color source inspected live: https://gamma.app/. Auth and workspace updated and recaptured.
- Not verified: live system reduced-motion preference changes, real mobile hardware/touch keyboard, hosted email.
- Open observation: browser console reported one MutationObserver invalid-node error without a source URL. No app malfunction observed; origin not established. Do not claim a clean console.

## Workspace
- Browser: saved message, disabled AI fallback, taxonomy skill with beginner level, experience and goal intent confirmation, reload persistence.
- Desktop/mobile screenshots; 390px document width equals viewport width.
- Fixed message reset after durable save; input retained on failed persistence.
- Automated: ownership, stale profile prevention, invalid skills, explicit AI proposal confirmation, editable levels, durable requests and auth regression.
- Live AI intentionally disabled at user request. No real API calls performed. Generated goal/path/lesson interfaces remain pending.

## Roadmap, classroom and progress — v0.5
- Browser: opt-in sample draft, explicit acceptance, quiz scoring, saved exercise reload, explicit self-reported completion, progress counts and shorter-path acceptance preserving history.
- Eight captures reviewed: roadmap, classroom, progress and workspace at 1440px dark desktop and 390px light mobile. No blocking overflow/readability findings.
- Browser: theme persists between routes; manual reduced motion removes Lenis classes and re-enabling restores them. Learning motion is lifecycle-scoped; physical mobile and live system-preference changes remain unverified.
- Review regressions: repeated browser event payloads save once; intentional new quiz attempts remain distinct; roadmap resumes the last unfinished visited lesson. Tests failed before fixes and passed afterward. Post-fix browser replay was not separately performed.
- Automated: 150 tests pass; production assets build. AI remains disconnected; sample content is authored and labelled. No live personalized generation or external-video discovery verified.

## Full journey regression — v0.5.1
- Desktop: workspace artifact → accepted roadmap → resumed classroom; saved exercise, scored quiz, explicit completion → 2/2 progress.
- Mobile: workspace → roadmap → classroom → reopen step → 1/2 progress with prior evidence retained. Saved a question and reloaded; text and offline provenance persisted.
- Found and fixed: Next/Previous lesson retained bottom-of-page scroll on LiveView patch. New lesson heading now receives focus and is visible with Lenis enabled and with reduced motion. Save events do not reset reading position.
- Responsive measurement: viewport and document widths both 1440px on desktop and 390px on mobile; browser viewport override compensated for existing browser zoom. Temporary overrides reset afterward.
- Light/dark states remained readable; persistent preference and reduced-motion control verified. Roadmap photo transform changed during actual scroll. Active navigation styling now differs from hover.
- Checks: 150 Elixir tests, 2 JavaScript hook tests, format/compile checks and asset build pass. Browser console continues to report an unattributed MutationObserver error; no source location or flow interruption observed. Physical phone input and OS preference changes remain unverified.

## Console investigation and conversation workspace — v0.6
- Reproduced the observer error with the hidden Phoenix browser-reload iframe enabled. Removed it: no new error. Restored it: a fresh error appeared. Neither the bundled app JavaScript nor the Phoenix frame code contains MutationObserver calls; the early page-level error listener did not capture the error. Underlying browser integration source is not identified.
- Development workaround: browser reload frame is opt-in (GUIDES_BROWSER_RELOAD=1). Server code compilation/reload stays available. Refresh the browser manually after changes. Production does not include this frame.
- A fresh tab on `/workspace` had zero error logs after mount, message submission and worker update. Old errors remain in the original tab's accumulated history.
- Desktop: persistent sidebar, scrollable conversation, stationary composer, saved learning board; message submission follows latest saved request. Mobile at measured 390px: no horizontal overflow, Conversation/Board/Profile switching and dark mode verified. Profile draft survives panel switches; reload intentionally restores confirmed data.
- Saved board numbers come from account-scoped contexts. Automated coverage includes active path summary, draft retention and direct profile links. 152 Elixir and 3 JS tests pass; assets build.
- Actual provider calls, generated gaps/goals/content, physical touch keyboard and live OS preference switching remain unverified.

## Goals, gaps and theme icons — v0.7
- Desktop: selected a project goal, saved it, added PostgreSQL from the graph at intermediate target against a beginner profile; status correctly showed below target. Added a custom Elixir skill; status showed missing from profile.
- Mobile at 390px: reviewed 50-minute/two-step manual roadmap, accepted explicitly, opened manual practice brief, completed one step and saw 1/2 manual progress. No horizontal overflow measured on roadmap.
- Prior sample progress remained available with its saved question, quiz and completion/reopening evidence. Saved goals and requirements survived reload.
- Sun/moon/system icons replace the select. Dark mode worked on mobile; system-mode pressed state persisted after reload. Live OS theme changes are not separately emulated.
- Automated: 158 Elixir tests, 3 JS tests; format/compile/assets pass. Covers scoped data, stale writes/profile versions, invalid requirements, duplicate build reuse, no-gap state, manual lesson provenance, path selection and preserved history.
- No error logs observed in the browser during this flow. Live LLM calls remain disabled.

## v0.8 learning pace
- Domain/UI tests cover account isolation, stale writes, bounds, rounding, persistence, roadmap estimates and completion preservation after pace changes.
- Browser: saved 25 minutes / 4 days; roadmap showed 2 sessions for 50 minutes, Progress showed 1 session for 20 remaining minutes. Existing completion stayed 1/2.
- Narrow-screen dark: changed to 20 minutes, saved and reloaded successfully. Requested 390px viewport; browser reported 433px actual CSS width and matching document width (no horizontal overflow). Desktop override 1440px; light layout reviewed. Temporary viewport/theme restored.
- Browser console errors: none observed during this check. Reuses existing GSAP/Lenis lifecycle; no new motion behavior added. Real-device keyboard/touch remains unverified.
- Release checks: 164 Elixir tests, 3 JavaScript tests, format/compile and assets build. LLM remains disconnected.

## v0.9 workspace experience
- Browser replay: minutes → days → review → save; Back retains input. Save shows only Review after correcting LiveView panel replacement. Sidebar collapse/expand and persistence across navigation verified.
- Reviewed 1440px requested desktop classroom; narrow viewport reports 433px actual CSS width. Mobile workspace document width matched viewport, with a locally scrolling navigation strip. Dark study flow and reduced-motion navigation verified.
- Input computed shadow is none, with a thin border and deliberate focus indication. Classroom retains genuine saved practice content; no generated lessons claimed.
- No console errors observed. Final checks: 164 Elixir tests and 6 JS tests; assets build. Physical mobile keyboard/touch and live OS preference changes remain unverified.

## v0.10 workspace and classroom
- Desktop light: reviewed conversation, composer, saved board/resume card and three-column classroom with outline progress and section shortcuts.
- Narrow dark: verified learning board, direct resume, Finish anchor/focus, completion and reopening with live outline counts. Browser reported 433px CSS viewport and document width; no horizontal overflow.
- Existing synthetic manual path returned to 1/2 completed after the reversible completion/reopening check; both events retained in history. No console errors observed. Temporary viewport and theme restored.
- Final release: 166 Elixir tests, 6 JS tests, assets build. Real-device keyboard/touch and live AI remain untested/disconnected.

## v0.11 classroom draft recovery
- Desktop: board resume → classroom, type draft → previous lesson (empty editor) → next lesson (draft restored), save exercise, restore from history. Repeated restore refused to overwrite current text.
- Narrow viewport requested 390px, reported 433px CSS width: restored editor retained text and received focus; classroom and workspace had no horizontal page overflow. Screenshot reviewed; viewport reset.
- Browser console errors: none observed. Saved evidence remains account/lesson scoped; automated tests reject foreign-lesson restoration and check the completed learning-board state.
- Release: 168 Elixir tests, 7 JS tests and assets build. Drafts survive classroom navigation only, not refresh/leaving; physical mobile keyboard/touch remains unverified. LLM remains disconnected and untested.

## v0.11.1 softer fields and vertical navigation
- Browser: mobile workspace rail measures 60px collapsed / 240px expanded, flex direction column; board → classroom retains left rail. No horizontal page overflow. Classroom textarea has 0px border and soft shadow. Desktop classroom screenshot reviewed; no console errors observed.
- Checks: 168 Elixir tests, 8 JS tests, asset build. Mobile dimensions remain an emulated viewport, not a physical-device check. LLM disconnected.

## v0.12 saved-work categories
- Desktop: Questions empty state, save question immediately visible, Exercises excludes questions, All restores full history. Narrow layout: Questions and expanded saved text reviewed; left rail and borderless fields retained; no horizontal overflow.
- No console errors observed. Viewport reset after requested 390px and 1440px checks. Physical touch/keyboard remains untested.
- Automated: 169 Elixir tests, 8 JS tests and assets build. New test covers save while another category is selected, activity refresh on completion, and reset/isolation when changing lessons. LLM disconnected.

## v0.13 manual roadmap revision
- Desktop: edit estimate, review 50→55 minutes, accept version 2; existing 1/2 completion retained. Cancel leaves accepted version unchanged. Editor heading receives focus.
- Mobile: editor cancellation and classroom continuation checked at 390px; document width 390px, textarea borders 0px with soft shadows. Left rail retained. No observed console errors; viewport reset.
- Readable lesson names now appear in progress evidence. Automated cases cover changed criteria resetting current completion while preserving history, invalid estimates and stale-tab rejection. 172 Elixir / 8 JS tests pass; asset build passes.

## v0.15 navigation and next-step clarity
- Desktop workspace → roadmap: grouped menu preserved, next lesson and 1/2 completion visible. Roadmap → classroom resumes the correct lesson. Shared navigation retains panel buttons so drafts are not discarded by panel switching.
- Narrow viewport requested 390px (browser reported 433px CSS width): no horizontal overflow; expanded left menu exposes preferences within viewport. Account disclosure opens, dark/light controls work, classroom reading layout reviewed. No console errors observed; override reset. Physical-device touch/keyboard remains unverified.
- Regression test covers accepted-path resume/status; draft criteria revisions suppress the accepted progress summary. 173 Elixir tests, 8 JS checks and assets build pass. LLM disconnected.

## v0.17 public product tour
- Desktop homepage: signed-in welcome, hero, classroom tour transition and anchor-to-preview focus checked. Returning to the workspace displays its welcome.
- Mobile viewport requested 390px, browser reported 433px: progress tour fits without horizontal page overflow. Screen controls remain reachable; viewport reset. No observed console errors during landing → workspace transition.
- Automated: signed-out signup route, signed-in return route, tour switching and absent system/motion controls covered; system reduced-motion behavior without a button covered in JS. 176 Elixir / 9 JS checks and assets build pass. Physical-device and OS preference toggling not browser-tested in this pass.
- Final visitor check: logging out returns to the public landing page; Find your next step opens registration. Registration renders without the motion button or console errors.

## v0.21 conversational setup
- Research: [Typeform one-question pages](https://help.typeform.com/hc/en-us/articles/38099463383188-How-to-add-multiple-questions-to-a-form-page), [AI clarification](https://help.typeform.com/hc/en-us/articles/31042031941780-Clarify-with-AI), and [Mozilla PDF.js worker example](https://github.com/mozilla/pdf.js/blob/master/examples/webpack/main.mjs). Applied focused questions, saved single-choice progression, reviewable AI proposals and local CV extraction.
- Separate QA only: live discovery showed a pending indicator, proposed SQL/JavaScript and excluded desired-but-unused Elixir. Explicit acceptance preceded familiarity. Real browser choice clicks exposed the reserved `value` payload collision; named `choice` fixes it. Selection and detail question survive reload. Shared ledger $0.40 reserved of $5; no learner account mutation.
- Synthetic PDF: same-origin worker extracted visible text, review stayed local until Use this text, then saved answer survived reload. No console errors observed in that check. TXT, oversized and unsupported files covered in JS; scanned/password-protected PDF and DOCX are unsupported, with paste fallback.
- Scrolling: measured 390×667 CSS viewport reached footer (bottom 606.8) without horizontal overflow. Later desktop/mobile requested sizes were scaled by browser zoom: actual 1518×666 and 433×741; both reached footer and no horizontal overflow. Viewport override reset. Physical mobile keyboard and a confirmed 100% browser zoom are not verified.
- Homepage CTA reaches setup with the QA selected path temporarily disabled; selection restored afterward. Entrance captured during fade; placeholders observed changing between examples. Focused textarea has 0px border, no outline and a visible soft shadow. Reduced motion covered in JS, not live OS toggling.
- `mix precommit`: 195 tests pass. `node --test assets/test/*.test.mjs`: 15 pass. `mix assets.build`: succeeds, including PDF worker. Existing schema and shared budget unchanged. Install updated npm dependencies before building.
