# Model budget: Claude, cloud sessions, Codex (D-077)

Goal: every task runs on the pool that does it well for the least scarce budget. Claude local
tokens are the scarcest; cloud-session bonus credits and Codex quota are spent first on work
they do well. Model and effort per Claude agent: docs/agent_usage.md. Art rules: docs/art_rules.md.

## 1. The three pools

| Pool | What it is | Best at | Not for |
|---|---|---|---|
| Claude main session (local) | Opus 5.5, effort low, this checkout | Orchestration, decisions with the developer, approvals, emulator testing, merging, small fixes | Long independent builds, bulk generation |
| Claude cloud sessions (bonus credits) | Claude Code sessions on GitHub branches, run while the Mac sleeps | Self-contained tasks ending in a branch or PR: art sets via the rig pipeline, design/balance proposals, feature branches, test suites, refactors | Work needing approval mid-way, the emulator, files another session is editing |
| Codex (ChatGPT plan) | `codex exec`, local, default model gpt-6-sol at low effort | Image generation with references, cross-model code review, test writing, typing/lint sweeps, translations, audits | Final decisions, commits, merging |

## 2. Routing rules

1. **Developer in the loop?** (approval, emulator, choosing between options) -> main session.
2. **Self-contained, ends in a branch/PR, > ~30 min of work?** -> cloud session, started from a
   pushed branch, one session per set of files.
3. **Needs image generation, a second model's opinion, or bulk text/test output?** -> Codex.
4. **Everything else short** (one edit, a grep, a status) -> main session inline, no agent.
5. Independent checks still apply to every pool: asset inspector (Codex) + art-reviewer for art (D-065,
   D-072), lint + tests + code review for code, developer approval before wiring.

## 3. Claude main session (local)
- Locked to Opus 5.5 low effort (D-069). Keeps context small: delegates builds, reads only
  results.
- Owns: planning, approvals in chat, merging branches the developer accepts, live-device tests,
  final reports.
- Subagents only per docs/agent_usage.md §2-3 (Sonnet for the art-reviewer, Haiku for search; the inspector runs on Codex, D-080).
- Reuses finished agents with SendMessage; never two agents on the same files.

## 4. Cloud sessions (bonus credits)
- Prerequisite: the base branch is pushed; the cloud environment runs `tools/ci/cloud_setup.sh`
  as its setup script (Godot 4.8 headless + gdtoolkit) so `make lint` / `make test` work there.
- One task per session, written as a complete brief: files, rules (CLAUDE.md, D-065), what done
  looks like, branch name. The session pushes its own branch and opens a draft PR when code or
  docs change.
- Good cloud tasks (in priority order):
  1. Enemy/character animation sets through `tools/art/animate_ref.py` (Runner, Tank, Elite,
     Boss), each ending with inspector + reviewer verdicts and previews for approval.
  2. Gameplay design + balance proposals for new content (Speedster, Boss, biomes).
  3. Feature branches already approved in chat (e.g. wiring an approved art set).
  4. Test coverage and refactors from docs/roadmap.md.
- Sequencing: sessions that edit the same file run one after another (Runner then Tank both edit
  `animate_ref.py`).
- The main session reviews each result (diff, previews) before telling the developer it is done.

## 5. Codex
Command base: `codex exec -m gpt-6-sol -c model_reasoning_effort=low --skip-git-repo-check -s workspace-write ...`
(default model gpt-6-sol, effort low; raise effort per task only on the developer's word) (image work adds
`--enable image_generation -i <ref.png>` and a `$imagegen` prompt; see docs/agent_usage.md §4).

| Use | How | Output |
|---|---|---|
| Image generation | Reference images with `-i`, 8-part prompt (plan §3, D-070) | PNGs under `art_src/` only, logged in the ledger as "Codex built-in image_gen" |
| Redraw key poses the rig cannot sell (D-073) | Reference + current frame, one pose per call | Replacement frame in `art_src/`, then inspector |
| More art types | Upgrade icons, UI buttons/panels, biome props/tiles, pickups, VFX sprites | Sets under `art_src/`, inspector + reviewer as usual |
| Cross-model code review | `codex exec review` on a branch before squash-merge | Findings; the main session decides what to fix |
| Test writing | Scripts + GdUnit4 conventions, in a separate worktree | Tests on a branch; kept only if `make test` passes here |
| Typing / lint / magic-number sweeps | One folder per run | Proposed diff on a branch |
| Localization | Translate `localization/strings.csv`, keys untouched | New language columns for review |
| Audits | balance_data.md vs .tres vs GDD; docs consistency | A report, no edits |
| Asset inspection (D-072, D-080) | `tools/art/inspect.sh "<brief>" <images>`, read-only sandbox, prompt `tools/art/inspector.md` | A D-075 critique; FIX items fixed before the next step |

Codex rules:
- End every prompt with its scope limit (images: "Only generate and save the image. Do not run
  tests, lint, builds or any other command.").
- Codex never commits, pushes or merges; the main session reviews and commits.
- Never run Codex on files a cloud session or agent is editing.
- Regenerate only what failed (plan §7); max 3 fix rounds per set.

## 6. Spending order per task type

| Task | First choice | Fallback |
|---|---|---|
| New animation set | Codex image_gen draws every pose; main or local session fits it in the rig (D-081) | - |
| Hard pose / redraw | Codex image_gen | - |
| New static art (icons, props, UI) | Codex image_gen | - |
| Inspect art | Codex (`tools/art/inspect.sh`, required) | - |
| Review art sets | Claude Sonnet art-reviewer (required) | - |
| Design / balance proposal | Cloud session | Main session |
| Feature code | Cloud session (approved scope) | Main session |
| Tests, lint sweeps | Codex | Cloud session |
| Code review before merge | Codex review + code-review skill | - |
| Translations | Codex | - |
| Approvals, emulator, merges | Main session | - |

## 7. Tracking
- Each cloud session and Codex run is named in the PR or commit body ("cloud session",
  "Codex review") without AI attribution in titles or trailers.
- Art assets log the tool and model in docs/asset_ledger.md as before.
