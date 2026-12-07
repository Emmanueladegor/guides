# Typed live flow and outage recovery

Tested with an isolated QA learner, using the configured live LLM. No CV upload required.

## Typed onboarding

Current experience: React and JavaScript Shopify dashboards, SharePoint SPFx, daily ChatGPT/Copilot use, no RAG or AI application deployment.

Goal: learn AI application fundamentals, RAG and evaluation, then deploy an internal document assistant for a client.

- Discovery did not infer RAG or AI engineering from AI tool usage.
- Initial planning omitted deployment. After prompt correction, live planning retained four milestones: AI Engineering, RAG, model evaluation, deploy and operate the assistant.
- Accepted the path with 30-minute sessions and three study days per week.
- First live lesson defined LLM, prompt, structured response and the backend boundary. Its example is an explicitly labeled scaffold, not a completed model integration.
- RAG lesson explained ingestion, chunking, embeddings, retrieval, vectors and top-K. Its illustrative lexical retrieval example is labeled a placeholder, not real embeddings.
- Saved an explicitly marked QA exercise note; answered the two-question quiz; recorded synthetic completion and navigated to RAG.
- Progress retained 1/4 completion and the correct next lesson after reload. Completion remains self-reported and distinct from quiz scores or reviewed mastery.

## Controlled AI failure check

LiveView regression inserts a timeout failure with saved goal and experience, then exercises the visible manual-path form, pacing, plan review and acceptance. It verifies no additional AI request is created and the manual origin remains visible.

The live provider was not disabled. Existing provider-failure tests cover missing configuration, invalid output and adapter failures. Saved lesson briefs remain an alternative when lesson generation is unavailable. Manual paths are optional and never presented as AI recommendations.

## Scope

This run verifies typed setup through real generated teaching, saved work and persisted progress. It does not certify completion of the practice projects or teaching quality for every possible generated lesson.
