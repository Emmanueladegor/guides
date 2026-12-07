# Elixir reliability review, 7 December 2026

## Scope and findings

Focused source review of the AI request/worker boundary, goal comparison and persisted progress. This is not a claim of a full security audit or production readiness.

| Boundary | Evidence | Decision |
|---|---|---|
| Supervision | `lib/guides/application.ex` starts Repo, Oban, PubSub and Endpoint under a supervisor | Use established OTP-backed services; do not create a process per learner without a lifecycle requirement. |
| Durable AI | `lib/guides/ai.ex` creates an account-scoped request and Oban job in one database transaction | Navigation does not own generation; idempotency and active-request checks prevent routine duplicate submissions. |
| External failures | `lib/guides/ai/generate_worker.ex` validates provider result shape before applying validated model data | Fixed unexpected adapter exceptions leaving requests running. Rescue is confined to the provider call, not the transaction or whole worker. No raw exception message is saved. |
| Data validation | Ecto changesets and `Guides.AI.Validator` enforce application contracts | Model output remains data; it does not execute code or directly confirm a profile or accept a path. |
| Account isolation | `Accounts.Scope` is required by contexts; owned records are queried by user ID | UI-submitted IDs are not authority. Foreign-path/request tests cover denial. |
| Consistency | Learning writes use transactions; completion uses step fingerprints and accepted versions | Changed completion criteria require new completion; prior evidence stays in history. |
| UI boundary | LiveViews delegate to contexts; JS handles animation, PDF extraction and clipboard interaction | Core capabilities remain in Elixir. Supporting UI libraries follow the organizer clarification supplied by the participant. |

## Bug reproduction and fix

A test provider raising an exception reproduced an uncaught RuntimeError after the request was persisted as running. A malformed adapter return also bypassed the expected result cases. Added a narrow adapter boundary returning a terminal `provider_error` for unexpected shapes or exceptions. Tests prove the request becomes failed, has no result, does not persist exception text and permits a later request. Existing bounded transient retries remain unchanged.

Expected configuration, authentication, timeout, rate-limit and validation failures now have shared plain-language explanations in journey, classroom and workspace. Saved answers are retained. No production failure was manufactured and no live model call was required for this release.

## Verification and remaining work

- `mix precommit`: 214 tests passed, including provider failures, account isolation and changed-path history.
- `mix assets.build`: passed.
- Source review checked the relevant paths; no claim of exhaustive code review.
- A live process kill or machine outage is a separate operational failure class. This change addresses adapter exceptions, not every possible interrupted-job scenario.
- User end-to-end acceptance and final demo recording remain pending. Live tutoring is not connected. In-app video playback remains an optional verification item.
