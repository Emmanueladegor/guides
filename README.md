# Gu!des

A conversational adaptive learning workspace for developers working toward a role, project or new stack.

**Stack:** Elixir, Phoenix, LiveView, Ecto and PostgreSQL. Built for Proxify’s far-distance challenge.

## Current version: 0.1.0 foundation

Registration, local email confirmation/login, optional passwords through account settings, logout, protected workspace and health endpoint are implemented. Learning profiles, AI conversation, roadmaps and lessons are not implemented yet. This is a testable foundation, not the finished hackathon entry.

## Run locally

Requirements: Elixir 1.20 / Erlang OTP 29 and PostgreSQL 17 (the versions tested during development). Dependencies are pinned in `mix.lock`.

On macOS with Homebrew:

```sh
brew install elixir postgresql@17
brew services start postgresql@17
mix local.hex --force
mix local.rebar --force
mix setup
mix phx.server
```

Open http://localhost:4000. Local PostgreSQL defaults to the current operating-system user, no password, and localhost. Override `PGUSER`, `PGPASSWORD` and `PGHOST` in your shell if needed. Never commit environment values. `.env.example` describes configuration; the app does not automatically load `.env` files.

### Test the preview

1. Open `/users/register` and enter a test email address.
2. Open http://localhost:4000/dev/mailbox in another tab. Local development captures mail here instead of sending it externally.
3. Follow the confirmation link and confirm the account.
4. Open `/workspace`; try account settings and logout.
5. Revisit `/workspace` after logout: it must redirect to login.

Development mailbox and dashboard routes are not enabled in production. No real email provider or hosted deployment has been configured yet. Production requires database credentials, `SECRET_KEY_BASE`, host settings and a real mail delivery adapter. Local signing keys change on restart unless configured, so you may need to log in again.

## Automated checks

```sh
mix test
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
Run `npm ci --prefix assets` before `mix assets.build`. Auth uses GSAP and Lenis with reduced-motion support. The latest auth design has passed compilation and regression tests; browser motion verification is pending.
