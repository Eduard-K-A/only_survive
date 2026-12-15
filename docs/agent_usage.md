# Agent and model usage (D-069)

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
- Use Codex only for what Claude cannot do (image generation with reference images).
- Verified 2026-12-15: in `codex exec` (non-interactive) the built-in image tool is
  **not available** on gpt-5.6-terra or gpt-6-luna. Until that changes, image work stays on
  Figma generate_image (D-068); do not burn Codex quota on retries.
- Default Codex settings when used: `-m gpt-5.6-luna -c model_reasoning_effort=low -s workspace-write`,
  prompt on stdin, reference images with `-i`, output only under art_src/.

## 5. Image generation cost
- Figma generate_image uses Figma AI credits: batch a full set per call round, max 3 fix rounds
  (plan §7), regenerate only the assets the reviewer failed.
