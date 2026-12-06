# Gu!des work log

| | |
|---|---|
| Stack | Elixir, Phoenix, LiveView; PostgreSQL |
| Interface | Web |
| Coding agent | Codex; session model recorded in available session metadata |
| Product LLM | Pending provider access verification |

## D1. Build with Elixir and Phoenix LiveView
- **When:** December 6, before implementation.
- **Area:** Architecture.
- **Context:** Deliver conversational learning with persistent progress in an unfamiliar assigned stack.
- **Options:** Rust/Axum or Elixir/Phoenix/LiveView.
- **Choice:** Elixir/Phoenix/LiveView, approved by the participant.
- **Why:** Integrated realtime UI and authentication reduce integration work under the deadline; accepts a new functional programming model.
- **Agent role:** Compared tradeoffs and wrote plan; participant selected Elixir and asked to begin.
- **Commits:** `4ee5b87`, `f5d6a1b` (planning/configuration); implementation follows.
- **Looking back:** Generated foundation plus workspace passes 116 tests; preview runs locally.

## D2. Own sessions in Phoenix; persist in PostgreSQL
- **When:** December 6, before implementation.
- **Area:** Authentication/data.
- **Context:** Account-specific learning must survive refresh and AI outages.
- **Options:** Phoenix generated auth or external Supabase Auth; local/hosted PostgreSQL.
- **Choice:** Start generated Phoenix auth and local PostgreSQL; keep deployment database configurable for Supabase.
- **Why:** Idiomatic tested starting point without blocking local development on external accounts; hosted provider still needs verification.
- **Agent role:** Participant suggested Vercel/Supabase as possible services; agent retained them as deployment options, not assumed credentials.
- **Commits:** `4ee5b87` (decision recorded); auth implementation follows.
- **Looking back:** Local auth suite passes; real email/hosting remain unverified.
