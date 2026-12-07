# Starter-kit audit, December 7

Reviewed the cloned starter README, STACK_TIERS.md, .worklog/README.md and skills.json. These source files were not changed. The application skills.json is byte-for-byte identical to the clone.

## Required capabilities

| Requirement | Build evidence | Limit or remaining check |
| --- | --- | --- |
| Store skills, levels, experience and goal | Profiles, Journey and Goals contexts; profile reload and unknown-level regression tests | Overall familiarity is not a rating for every skill. |
| Gap analysis starts from skill graph; skills can be added/removed | Starter taxonomy, catalogue/custom identity validation, editable profile and goal requirements | Live testing exposed an unrelated valid ID replacing a custom technology. D50 corrects this; unfamiliar names stay custom. |
| Learning path | Reviewed AI proposal, ordered steps, estimates, explicit acceptance and persisted lessons | Plans are model proposals; generated content is not a certified curriculum. |
| Done, next and changed-path behavior | Append-only completion/evidence, versioned paths, changed-criteria regression, progress reload | Completion is self-reported, not automatically inferred from quiz scores. |
| Working agent including failure | Real discovery, planning and lesson calls; bounded jobs, retry, saved answers, optional manual path and saved practice briefs | Live tutoring and AI exercise grading are not connected and must not be claimed. |

## New extensions

New generated lessons explain relevant source-skill connections and what still differs. The source names must exist in the learner profile. Unknown levels do not grant mastery or automatically skip work.

Activities have two to four timed actions, a visible stopping artifact and a return instruction. Their sum cannot exceed the saved session length, with 20 minutes used when no preference exists. Activities and notes persist; a missed day does not erase them. Saved activities keep their original timing when preferences change. Existing saved lessons are not silently rewritten.

## Submission requirements and unresolved evidence

- Public repository and local-run README: present. Implementation is on feat/learning-workspace; submit that branch clearly or deliberately merge through normal history before submission. Do not assume default main contains the latest build.
- Stack: core behavior is Elixir/Phoenix/LiveView with Ecto/PostgreSQL. JavaScript supports browser behavior. The starter tiers place Elixir in far for JavaScript/TypeScript homes. The participant's actual assigned tier must be verified against their dashboard; this audit does not infer it from their chosen stack.
- Timing: first repository commit is December 5, after the supplied December 4 kick-off. This checks git chronology, not independent provenance of every imported file.
- No client data: QA uses fictional scenarios. Keep real CVs, emails, keys and account IDs out of submission artifacts. Do not copy raw agent-session logs without review and redaction.
- Decision log: all IDs retained, fields normalized, verified commit references added. Historical omissions are explicitly disclosed; missing alternatives/trailers cannot honestly be recreated retroactively. The organizer's removal of the 200-line cap is recorded as participant-supplied clarification.
- Agent files: AGENTS.md and planning/review artifacts exist. Sanitized native session-log export is still pending. Curated QA notes are not a substitute for native session logs.
- Demo: screen recording only, maximum three minutes, all five capabilities visibly working, including changed-path behavior and AI failure. Recording and submission are still pending. Extensions should be shown if claimed; the starter says they break ties rather than adding base points.
- History: preserved. No squash, rebase, amend or force push used in this audit.

## Verification

New regression tests first failed for missing context, absent UI sections and the catalogue mismatch, then passed after implementation. The live QA scenario moved from JavaScript/React into Elixir/Phoenix/PostgreSQL with no RAG requirement. A real lesson generated a 20-minute activity (5 + 7 + 5 + 3), source-skill explanations, and persisted saved notes without completion. Desktop activity layout and narrow-screen overflow were checked. A second real lesson, Phoenix routing, produced a 5+8+4+3-minute design activity within its longer 25-minute lesson and a subsequent controller implementation step to resume. The Short activity navigation link was verified after reload.

The live lesson also exposed imperfect prose and a syntax-incomplete code example. Prompt instructions were tightened for complete definitions and non-repetitive resume guidance. This does not establish universal code correctness; the service does not execute learner or generated code. Review examples while practising.

## Final submission update

The checklist above records the earlier audit state. The implementation is now on public `main`. The approved 2:55 demo was uploaded as unlisted; its URL is shared directly, not published in this repository. The participant also approved the corrected v7 edit; it has now been uploaded as Unlisted, with HD processing complete and no issues reported by YouTube. All five capability sections, CV import, path revision and the controlled missing-key case remain in the cut.

GitHub Actions run 47869658522 passed compilation, formatting, 229 Elixir tests, 25 browser-hook tests, the launcher test, asset build and decision-history validation. Automated provider tests use controlled responses; live API evidence is separate.

[Native session excerpts](../agent/session-excerpts.md) provide selected authentic technical Codex responses; participant direction is summarized in the work log. This is a privacy-reviewed excerpt export, not a complete transcript. Historical work-log omissions remain disclosed. The participant must still confirm their assigned stack distance in the dashboard and submit the form.
