# Editable CV skill discovery — v0.22

Tested only with automation-qa@example.test and a synthetic CV. No learner-account resets or writes. Typeform's one-question-at-a-time and short contextual clarification patterns informed the flow: https://help.typeform.com/hc/en-us/articles/31042031941780-Clarify-with-AI

- A synthetic CV longer than 2,000 characters put technical skills in its final section, with a fake phone/email in the header and Elixir/Phoenix explicitly described as future goals. Live OpenAI extraction returned Microsoft 365, Dynamics 365, SharePoint, Power Apps, Power Automate, SQL, Python, TypeScript, Azure OpenAI Service, Azure AI Search and REST API; no phone/email or future-goal skills appeared.
- Review replaces input. Removed chips, added a custom skill, reloaded, confirmed, and returned with Back. Edits persisted without new AI requests. Added-field reset verified in the actual mobile browser.
- Native scrolling reached the bottom controls. Actual CSS viewport 390×666 had scrollWidth 390. Short desktop 1365×600 had scrollWidth 1365. Earlier desktop review also inspected at approximately 1518×853.
- Verified incoming GSAP styles during transition (clip-path, opacity, translate) and route drawing; focus moved to the new heading. Reduced-motion behavior covered by hook regression tests. This was browser viewport testing, not physical-device keyboard testing.
- The existing shared testing cap remains $5. One live request reserved $0.05: ledger rose from $0.45 to $0.50; edits/animation made no paid requests. Reserved amounts are conservative, not exact provider billing.
- `mix precommit`: 201 passing tests. Browser hooks: 16 passing tests. `mix assets.build`: successful.
- Final review fixes have failing-then-passing tests: pre-transmission CV contact filtering, late roadmap result isolation, maximum-length UTF-8 skill lists, and Back restoring chips rather than defaulting to paid rediscovery.

Limits: PDF/TXT only; no OCR or DOCX. File reading remains local; sanitized text is sent for AI extraction. Extracted text over 16,000 UTF-8 bytes receives an explicit shorter-CV request rather than silent truncation. AI proposals are still editable and require confirmation. Phone/email/URL filters do not claim complete personal-data anonymization.

# Coordinated motion — v0.23

- Re-enabled the single root Lenis owner for the journey, sharing GSAP's ticker with ScrollTrigger. No second scrolling instance or animation loop. Native touch handling retained (`syncTouch: false`); textarea/pre/nested scroll opt-outs remain.
- Actual browser checks on automation-qa: DOM reports the Lenis owner; removing a chip produces live Flip transforms that clear on completion; mobile width 390 has no horizontal overflow; wheel scrolling reaches Continue; Next from the bottom returns the focused heading to the viewport.
- Distinct entry, directional question and bounded choice/chip timelines. Map progress changes by chapter, not by every saved answer. Queued/running AI status shares one visual phase.
- 201 Elixir tests and 19 JS tests passed. Regression checks include one owner across patches, reduced-motion cleanup and no competing native scroll when Lenis handles question navigation. No paid AI request was needed for these motion checks.

# CV extraction and inference — v0.24
- Reproduced failures before fixes: unconstrained output schema, inferred proficiency, lost inference labels, old-prompt cache reuse.
- Existing learner failure: 15,277-character input, two failed attempts, invalid_output. Rejected raw output was not stored; exact violated rule cannot be reconstructed.
- Live existing OpenAI worker, QA account only: synthetic CV with over 30 named technologies and skills at its end returned 20 proposals, first attempt, 495 completion tokens. Contact details and future Elixir/Phoenix goals absent.
- Exact React/Supabase ecommerce input returned React.js and Supabase explicitly plus JavaScript, HTML, CSS and API inferred; first attempt, 210 completion tokens. All inferred levels unknown.
- Kept 2,000 output-token bound and 32,000-byte payload bound, two-attempt limit and five-cent reservation. Ledger increased from 65 to 75 cents. No learner-account writes or reset.
- Live provider verification used durable QA requests through the running worker; chip labels/removal/reload covered by LiveView tests, not a new manual browser pass.
- Final verification: mix precommit passes all 204 tests, including formatting and warnings checks. No JS behavior changed.

# Goal-led workflow — v0.25
- Reproduced missing automatic planning and per-ack save-label swaps in failing LiveView/JS tests before fixes.
- Separate authenticated QA browser: confirmed existing skills/experience, changed goal to forward-deployed AI engineering, submitted, received a real three-requirement proposal, reviewed it, chose 30 minutes / three days and built a 180-minute practice roadmap.
- No target-skills input in the connected flow; previously chosen targets cleared when goal changed. Back to accepted focus covered by regression, with no duplicate AI request.
- Desktop roadmap visually inspected. Mobile was not re-tested in this pass. Saving state now settles after server acknowledgement and a quiet interval; both labels retain a shared layout footprint.
- 206 Elixir tests and 19 JS tests passed; assets built. User learner data untouched.

## D38: Route, progress and video resource verification

- 209 Elixir tests and 20 JavaScript tests pass; assets build and diff whitespace checks pass.
- Browser QA on automation-qa verified the proposed gap map, connected milestones, practice minutes and goal flag. Existing classroom showed current and upcoming work. Marking the QA step complete changed its route label to Done; reopening restored You are here. Learner account was not changed. No new model requests were needed.
- Component tests cover proposed versus completed state and safe curated embeds. Matching rejects unrelated titles, including Storage, rather than accidentally treating them as RAG.
- Resource sources: IBM Technology https://www.youtube.com/watch?v=T-D1OfcDW1M and freeCodeCamp publisher page https://www.freecodecamp.org/news/learn-ai-engineering-with-openai-and-javascript (embeds Yjy837dDvOY). These are curated supplementary resources, not live search results. The older extended course is labelled with its year and separate time commitment.
- Browser limitation: opening the YouTube embed directly returned error 153 because it lacks an embedding page referrer. In-app iframe supplies strict-origin-when-cross-origin and a Watch on YouTube fallback; actual in-app playback has not been verified in this pass.
- Hackathon coverage: current profile and goal retained; gap reasons highlighted; ordered route includes estimates and criteria; persisted self-reported completion drives done/current/upcoming states; real LLM discovery, planning and lessons remain the existing agent work. Live tutoring is still explicitly disconnected.
- User copy preference: no em dashes in edited interface text, decision log or future model prose instructions. Existing saved generated content is preserved.
