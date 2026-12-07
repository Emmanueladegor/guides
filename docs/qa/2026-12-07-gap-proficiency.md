# Gap proficiency regression and full-flow verification

## Cause and change

The participant's accepted path contained only MS 365 although the AI proposed RAG, MS 365 and AI Engineering. Setup reused the overall intermediate familiarity answer as the level for every CV skill. RAG and AI Engineering were therefore classified as covered.

Setup now stores listed skills with unknown proficiency. The overall answer is sent to planning as experience_familiarity, accompanied by an explicit skill_profile. Individual levels can be reviewed in the profile. AI prompts distinguish tool use and job titles from demonstrated implementation or deployment. Old discovery caches are excluded on explicit rediscovery. Existing accepted paths and history are preserved.

## Automated checks

- Regression failed before the fix because all listed skills were intermediate.
- It now verifies unknown levels, confirm/missing gaps, all three retained requirements, path acceptance and completion of all three steps.
- Cache regression failed before the prompt-version change and passes after it.
- mix precommit: 221 tests pass.
- mix assets.build: passed.

## Browser flow in the separate QA account

1. Started at What have you worked with? and uploaded a synthetic TXT CV.
2. CV described SPFx, React, JavaScript, Shopify, REST APIs and daily ChatGPT/Copilot use, explicitly without AI implementation experience.
3. Discovery returned the web skills and named AI tools without adding RAG or AI Engineering.
4. Selected Built with it, supplied project experience and a forward-deployed AI engineer goal.
5. AI recommended RAG, access control and evaluation (canonical Machine Learning skill). All three remained in the accepted path.
6. Selected pace, reviewed setup, generated and accepted the path.
7. First lesson generated successfully. Saved a synthetic exercise and submitted wrong/right quiz selections: 1/2, then 2/2, with inline verdicts.
8. Explicitly completed the first step, used Next lesson, and exercised saved work and completion on the remaining two steps.
9. Final lesson showed completion/progress guidance rather than a nonexistent next lesson.
10. Progress showed 3 of 3 complete with separate exercises, quiz attempts and completion events. Reload preserved it.

Database verification confirmed all 11 QA profile skills remained unknown. The five live AI requests (discovery, planning and three lessons) were ready on attempt one. The participant's original one-step path remained intact.

## Limits

This check used TXT CV upload, not PDF or scanned documents. Synthetic completion tests persistence and navigation, not learning mastery. Generated lessons require learner review; a short practice path is not a claim of professional readiness. No live tutor or AI exercise grading was added.
