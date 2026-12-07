# Submission demo: 2 minutes 55 seconds

The local review edit uses real browser recordings and real model results. It includes a separate, labelled missing-key test. Playback runs at normal speed; cuts remove waiting and switch between the typed, CV and failure examples. Narration uses a male HeyGen voice and the edit uses Remotion. The review export is 1920×1080, from 1600×900 screen captures. It is not native 4K.

The participant approved the corrected 2:55 v7 edit, which restores chronological setup footage. It has been uploaded to YouTube as Unlisted, with HD processing complete and no issues reported by the upload checks. All five capability sections remain present. Use the new link shared directly with the participant; it is not published in this repository. A hosted application is not claimed here.

| Time | On-screen capability | Evidence |
| --- | --- | --- |
| 0:00–0:10 | Opening | Landing page, Build my learning path, sign-in |
| 0:10–0:26 | 1. Skill profile | Typed background, AI suggestions and review |
| 0:26–0:44 | 1. Skill profile: CV extension | PDF import, processing and removable proposed skills |
| 0:44–0:58 | 1. Skill profile | Experience and goal for a booking API |
| 0:58–1:11 | 2. Gap analysis | Goal-specific recommendations and reasons |
| 1:11–1:58 | 3. Learning path | Pace, reviewed profile, current and required levels, single acceptance, effort estimates, transfer explanation, twenty-minute activity, saved practice and quiz feedback |
| 1:58–2:09 | 4. Progress check | Self-reported completion and next step |
| 2:09–2:25 | 4. Progress check: path revision | Edit criteria, review, accept, then show completion reset for the changed step |
| 2:25–2:36 | 5. Agent feature | Actual generated teaching content and generation state |
| 2:36–2:45 | 5. Agent feature: failure | Separate missing-key test, retained answer and manual review route |
| 2:45–2:55 | Closing | Earlier completion and saved exercise retained in history |

## Truthfulness and privacy

- The CV route is a separate optional-input example, not the origin of the typed booking-API profile.
- The participant explicitly allowed processing their CV for this test. The PDF itself and private contact details are not displayed in the demo or committed to Git.
- PDF text extraction happens in the browser. Email addresses and phone numbers are filtered from text sent for AI extraction; this is not a promise to remove every possible personal identifier.
- Skill suggestions, path proposals and lessons use actual provider responses. Subsequent visits can reuse persisted results.
- Completion is self-reported. Exercises are saved, not AI-graded. Knowledge-check feedback is distinct from completion.
- The path revision demonstration uses a disposable test account. Changing a completed step's criteria reopened that step: progress changed from 1 of 4 to 0 of 4 while its previous work remained in history.
- The failure demonstration uses an isolated environment without an API key. It does not alter the working learner environment or substitute fabricated model output.
- The approved video is Unlisted. Keep the watch URL out of public repository changes unless the participant asks to publish it.

## Release checks

On December 7: `mix precommit` passed 229 tests; JavaScript tests passed 25 tests; `mix assets.build` succeeded. Decision-log validation retains the explicitly disclosed historical trailer exceptions without rewriting history.

Keep the final export under three minutes. Check the uploaded version's playback, legibility and link access before submitting. The code, work log and agent configuration remain accessible in the public repository.
