# OpenAI connection setup

## Scope

The first enabled operation is conversational skill discovery: structured skill suggestions grounded in skills.json, custom skills, and a follow-up question. Suggestions must be selected and confirmed by the learner. Goal suggestions, generated gaps/paths and classroom lessons are separate operations still to implement.

## API access

Use an API project key from the OpenAI API Platform. Eligible ChatGPT Pro subscriptions may offer API credits through Settings → Billing; claim availability must be checked in the account. ChatGPT/API billing remain separate. No account identities belong in this repository.

Official references: [API quickstart](https://developers.openai.com/api/docs/quickstart), [API credits benefit](https://help.openai.com/en/articles/20001626-api-credits-benefit-for-eligible-chatgpt-subscriptions), [structured outputs](https://developers.openai.com/api/docs/guides/structured-outputs).

## Local startup

1. Stop the existing Phoenix server. Do not run an old disabled worker and enabled worker against the same database.
2. In a terminal at the repository root, run `./scripts/start-openai`.
3. The launcher selects gpt-5.4-mini for the verified testing limits. Enter the API key at the hidden prompt. Neither value is written to a file by the launcher.
4. Open http://localhost:4000/workspace. The header must say OpenAI skill discovery enabled. Send a synthetic example such as “I know Postgres and have built small SQL projects.”
5. Confirm a real follow-up and skill suggestions arrive. Select a suggestion, review the draft level, and save the profile. Reload to verify persistence.

The launcher uses process environment variables, not a browser-stored key. Never paste a key into chat, a message field, command arguments, screenshots or logs. On hosted deployments use the host's secret manager: AI_PROVIDER=openai, OPENAI_API_KEY and LLM_MODEL. Missing required values fail startup. Automated tests do not activate the network provider from shell variables.

## Failure and rollback

Timeout, rate limit and unavailable responses retry at most twice through the existing worker. Invalid output is rejected; refusal/authentication/configuration failures remain explicit failures. Saved messages and the manual profile remain available. Previously disabled messages can be explicitly retried after enabling the provider.

To return to offline mode, stop the server and restart with AI_PROVIDER=disabled. No saved learning data is deleted.

## Verification status

Mocked provider parsing/refusal/rate-limit tests and enabled-workspace regression checks pass. A separate QA account completed one live gpt-5.4-mini discovery call on 6 December 2026: ready on attempt 1, 1,159 prompt tokens and 92 completion tokens. The response survived browser reload; no console errors were observed. Five cents were reserved, leaving $4.95 of conservative allowance. Billing balance itself was not inspected.

## $5 testing guard

All OpenAI calls reserve five cents before transport from a database-wide $5 allowance (100 attempts maximum). Failed, timed-out and retried attempts retain reservations; actual billed usage will generally be lower. Reservations survive server restarts and account resets. Do not reset this table or start another database against the same API key during the testing allowance.

The provider accepts only gpt-5.4-mini, caps the complete serialized request at 32,000 bytes and completion tokens at 2,000, uses default service tier and no paid tools. At the verified standard rates ($0.75 input / $4.50 output per million tokens), a conservative byte-based input bound plus framing allowance stays below five cents. Reverify pricing before changing models or increasing limits: https://developers.openai.com/api/docs/models/gpt-5.4-mini. This guard covers this app/database, not unrelated API usage or future provider price changes.

Missing budget storage, exhausted allowance and unsupported models fail closed before network transport. Local tests mock all network calls. Live key entry and one paid smoke test are verified. Never use the user's demo account for QA; use the separate local automation account or isolated test fixtures.

## Live smoke-test finding

The model normalized JS and Postgres and asked a clarification, but also proposed Elixir from an aspirational sentence. That is an unresolved semantic-quality issue, not a confirmed existing skill. Suggestions remain unconfirmed and do not automatically write the profile. Guided setup and lesson generation are still offline/manual; successful skill discovery does not establish the complete agentic journey.
