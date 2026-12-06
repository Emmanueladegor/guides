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
- **Commits:** Pending first implementation commit; use Decision: D1 trailers.
- **Looking back:** Pending implementation evidence.

## D2. Own sessions in Phoenix; persist in PostgreSQL
- **When:** December 6, before implementation.
- **Area:** Authentication/data.
- **Context:** Account-specific learning must survive refresh and AI outages.
- **Options:** Phoenix generated auth or external Supabase Auth; local/hosted PostgreSQL.
- **Choice:** Start generated Phoenix auth and local PostgreSQL; keep deployment database configurable for Supabase.
- **Why:** Idiomatic tested starting point without blocking local development on external accounts; hosted provider still needs verification.
- **Agent role:** Participant suggested Vercel/Supabase as possible services; agent retained them as deployment options, not assumed credentials.
- **Commits:** Pending first auth implementation; use Decision: D2 trailers.
- **Looking back:** Pending delivery tests.
