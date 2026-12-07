# Transfer explanations and session activities

**Goal:** Explain how existing skills help with a new lesson and provide a concrete activity that fits the learner's saved session length.

**Architecture:** Extend the existing validated lesson response and persisted JSON content. Elixir supplies profile evidence and time budget, validates referenced skills and summed minutes, and LiveView renders plain text. Existing lessons, completion and history remain unchanged.

**Approaches:** A static analogy library is predictable but cannot cover open-ended goals. Prompt-only prose cannot enforce time budgets. Chosen approach: generative content with structured server validation and optional empty transfer list when no relevant connection exists.

**Design:** Above the explanation show What carries over: named source skill, reusable concept, and what still needs learning. Above practice show Your N-minute activity: ordered timed actions, a concrete stopping artifact and a resume instruction. It is a session-sized slice, not a claim to finish the whole lesson. Saving work uses existing evidence storage. Missed days never reset it. Saved activities retain their original time label after preferences change.

**Tech Stack:** Elixir, Phoenix LiveView, Ecto; existing OpenAI adapter. No new dependencies.

- [x] Add failing validator, lesson-context and UI persistence tests.
- [x] Extend lesson schema and prompt with transfers and session activity; pass saved time preference (20-minute default if unset).
- [x] Validate source names and positive action durations within requested budget; preserve old saved lesson rendering.
- [x] Render sections and verify save/reload, no automatic completion, and non-AI subject matter.
- [x] Review cloned starter requirements; normalize log fields honestly and add future compliance checks.
- [x] Run precommit/assets and live non-RAG generation.
- [x] Prepare commit with exact D48/D49/D50 trailers; verify push before final report.

No additional approval gate: participant explicitly authorized these two features after the proposed scope and asked to proceed. Existing learner data is preserved.
