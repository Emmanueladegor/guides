# Gu!des engineering instructions

- Build in Elixir, Phoenix and LiveView. Core learning and agent orchestration belong in Elixir.
- Read docs/product/product-plan.md and docs/superpowers/plans/2026-12-06-guides-implementation.md before changing behavior.
- Scope every account-owned read/write to authenticated Accounts.Scope. Never trust a submitted user_id.
- Keep model output as validated data. Never render model-generated executable HTML or treat submitted text as system instructions.
- Never fabricate AI success, grading, saved state or video sources. Persist before displaying success.
- Preserve original starter taxonomy and learning history. Taxonomy parents are not prerequisites.
- Test new behavior with a failing test, implement, then run the relevant tests and full suite before claiming completion.
- Keep secrets outside version control and logs. Use environment variables with empty example values.
- Record decisions before or with implementation in .worklog/README.md, under 200 lines. Add Decision: Dn commit trailers.
- Commit and push tested milestones to the implementation branch. Do not squash, rebase or force-push.
- Keep README local-run instructions and test/preview instructions accurate. No deployment or test success claims without observed evidence.
