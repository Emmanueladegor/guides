# OpenAI connection setup

## Scope

The first enabled operation is conversational skill discovery: structured skill suggestions grounded in skills.json, custom skills, and a follow-up question. Suggestions must be selected and confirmed by the learner. Goal suggestions, generated gaps/paths and classroom lessons are separate operations still to implement.

## API access

Use an API project key from the OpenAI API Platform. Eligible ChatGPT Pro subscriptions may offer API credits through Settings → Billing; claim availability must be checked in the account. ChatGPT/API billing remain separate. No account identities belong in this repository.

Official references: [API quickstart](https://developers.openai.com/api/docs/quickstart), [API credits benefit](https://help.openai.com/en/articles/20001626-api-credits-benefit-for-eligible-chatgpt-subscriptions), [structured outputs](https://developers.openai.com/api/docs/guides/structured-outputs).

## Local startup

1. Stop the existing Phoenix server. Do not run an old disabled worker and enabled worker against the same database.
2. In a terminal at the repository root, run `./scripts/start-openai`.
3. Enter a model ID available to the API project that supports Chat Completions structured outputs. Enter the API key at the hidden prompt. Neither value is written to a file by the launcher.
4. Open http://localhost:4000/workspace. The header must say OpenAI skill discovery enabled. Send a synthetic example such as “I know Postgres and have built small SQL projects.”
5. Confirm a real follow-up and skill suggestions arrive. Select a suggestion, review the draft level, and save the profile. Reload to verify persistence.

The launcher uses process environment variables, not a browser-stored key. Never paste a key into chat, a message field, command arguments, screenshots or logs. On hosted deployments use the host's secret manager: AI_PROVIDER=openai, OPENAI_API_KEY and LLM_MODEL. Missing required values fail startup. Automated tests do not activate the network provider from shell variables.

## Failure and rollback

Timeout, rate limit and unavailable responses retry at most twice through the existing worker. Invalid output is rejected; refusal/authentication/configuration failures remain explicit failures. Saved messages and the manual profile remain available. Previously disabled messages can be explicitly retried after enabling the provider.

To return to offline mode, stop the server and restart with AI_PROVIDER=disabled. No saved learning data is deleted.

## Verification status

Mocked provider parsing/refusal/rate-limit tests and enabled-workspace regression checks pass. No live API call or account billing configuration has been verified yet. Enablement is not proof of connectivity.
