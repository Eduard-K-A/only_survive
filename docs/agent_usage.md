# Agent and model usage (D-069)

Which pool does a task (Claude local, cloud sessions, Codex): docs/model_budget.md (D-077).

Goal: spend tokens only where they buy quality. Rule of thumb: do it in the main session
unless a separate agent is clearly cheaper or clearly better.

## 1. Main session (locked)
- Claude Code main session: **Opus 5.5, effort low**. Do not change model or effort
  unless the developer says so in chat.
- Raise effort only per task, on the developer's word.

## 2. When to spawn another agent
Spawn only when one of these holds; otherwise work inline:
- The task needs an independent opinion (art-reviewer, code review before merge).
- A wide search would flood the main context (many files / many web pages).
- A tool only another agent has (Codex image generation, see §4).
Never spawn for: one file read, a single edit, a grep, a short command, a status question.
Reuse a finished agent with SendMessage instead of starting a new one.
Never run two agents on the same files.

## 3. Model and effort per task type (Claude agents)
The asset inspector is no longer a Claude agent: it runs on Codex via `tools/art/inspect.sh` (D-080).

| Task | Agent | Model | Effort |
|---|---|---|---|
| Find files / code locations | Explore | haiku | low |
| Read a web page / summarise docs | web-fetch | default | - |
| Multi-source research | general-purpose | sonnet | medium |
| Art / animation set review (D-065) | art-reviewer | sonnet | medium |
| Re-review after a fix round | same art-reviewer via SendMessage | - | - |
| Code review of a PR | code-review skill | sonnet | medium |
| Architecture / hard bug the main session cannot solve | Plan / general-purpose | opus | high |
| Trivial mechanical edits | none (inline) | - | - |
Use `opus` or effort above medium in a subagent only with the developer's OK.

## 4. Codex (ChatGPT plan)
- Installed: codex-cli 0.177.4, signed in with ChatGPT. Models on this plan: gpt-6-luna,
  gpt-5.6-luna (listed), gpt-5.6-terra (current default).
- Use Codex per docs/model_budget.md (D-077): images, redraws, cross-model review, tests, sweeps,
  translations, audits. Codex never commits.
- Verified 2026-12-15: image generation works in `codex exec` when the prompt starts with
  `$imagegen` and `--enable image_generation` is passed. Reference images go in with `-i`
  ("Image 1 is the character reference..."). Test: the Chaser in a new pose kept its head, face,
  bone spikes, loincloth and ink style (art_src/codex_test/compare_chaser.png).
- Default model: gpt-6-sol, effort low (`-m gpt-6-sol -c model_reasoning_effort=low`).
- Command: `echo '$imagegen <prompt, save to art_src/...>' | codex exec --skip-git-repo-check
  -s workspace-write --enable image_generation -i <ref.png> -`
- End every Codex image prompt with: "Only generate and save the image. Do not run tests, lint, builds or any other command." (Codex otherwise runs `make test` on its own and spends quota.)
- Output only under art_src/. Log the model as "Codex built-in image_gen" in the ledger.

## 5. Image generation cost
- All image generation runs on Codex (D-081) and uses ChatGPT plan limits: batch a full set per
  round, max 3 fix rounds (plan §7), regenerate only the assets the reviewer failed.
