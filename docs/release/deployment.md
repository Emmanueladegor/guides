# Phoenix release handoff

Use a long-running host that supports WebSockets and PostgreSQL. The app does not require Vercel or Supabase Auth; Phoenix owns authentication. A managed PostgreSQL service can supply DATABASE_URL.

## Build

On a build machine matching the target OS/architecture with the README's Elixir/OTP versions:

```sh
npm ci --prefix assets
MIX_ENV=prod mix deps.get --only prod
MIX_ENV=prod mix compile
MIX_ENV=prod mix assets.deploy
MIX_ENV=prod mix release
```

Do not commit release output or credentials. A release built on macOS is not a Linux artifact.

## Runtime environment

Set DATABASE_URL, SECRET_KEY_BASE, PHX_HOST, MAIL_FROM and RESEND_API_KEY in the host's secret manager. MAIL_FROM must be verified with the mail provider. Configure PORT if the host requires it. No LLM key is needed for the offline preview, and setting one does not enable AI.

Run migrations once before starting the web service:

```sh
_build/prod/rel/guides/bin/migrate
_build/prod/rel/guides/bin/server
```

Use a private database connection or configure the managed provider's required verified TLS settings in runtime.exs before exposing a hosted deployment. Keep backups and migration recovery available. TLS termination must forward the original protocol correctly; Phoenix enforces HTTPS in production. The development mailbox is not available in the release.

## Deployment checks (not yet run against a host)

1. GET /health responds; check database connectivity separately.
2. Register a test account, receive real confirmation mail, sign in and log out.
3. Verify a second account cannot access the first account's paths or evidence.
4. Save a manual path, exercise and completion; restart and verify persistence.
5. Exercise WebSocket reconnect and narrow-screen navigation.
6. Confirm the UI still reports AI disconnected and no model requests are made.

Hosting and real email verification remain pending service configuration. The release helper is built; this document is not a claim of a live deployment.
