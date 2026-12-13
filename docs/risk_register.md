# Risk Register (live)

Owner: Dev · Review: at every phase gate and whenever a risk fires · Practice: BP-04
Score = Likelihood (1–3) × Impact (1–3). Score ≥ 6 needs an active mitigation task in the current phase.

| ID | Risk | L | I | Score | Mitigation | Trigger (what tells us it is happening) | Owner | Status |
|---|---|---|---|---|---|---|---|---|
| R-01 | Solo burnout / art bottleneck | 3 | 3 | 9 | Protected art days; 20–30% buffer; cut list; licensed VFX/audio packs allowed | Phase > 120% of timebox; skipped weekly review | Dev | Open |
| R-02 | Core loop not fun | 2 | 3 | 6 | Graybox first; P3 kill/pivot criteria; 2 tuning passes max | < 4/5 testers want another run | Dev | Open |
| R-03 | Performance at density on low-end | 2 | 3 | 6 | Pooling, caps, weekly device FPS log from P2 | < 55 FPS mid-range in density scene | Claude | Open |
| R-04 | Save/economy bugs (loss/duplication) | 2 | 3 | 6 | Tests first, atomic writes, idempotent settlement, kill-test matrix | Any S1 economy bug | Claude + Dev review | Open |
| R-05 | AI code drift / inconsistency | 2 | 3 | 6 | CLAUDE.md, small briefs, CI, review, architecture.md | Repeated review rejections | Dev | Open |
| R-06 | iOS signing / build surprises | 2 | 3 | 6 | iPhone smoke test in P2 | Blank build fails on iPhone | Dev | Open |
| R-07 | Play closed-test delay (personal account) | 3 | 2 | 6 | Decide O-001; recruit 20–25 testers during P6 | < 12 opted-in testers | Dev | Open |
| R-08 | Scope creep | 3 | 3 | 9 | MoSCoW, ordered cut list, pillar filter, feature freeze at alpha | New "must" items after P0 | Dev | Open |
| R-09 | Name or trademark conflict ("Only Survive") | 2 | 2 | 4 | Trademark/store search before marketing (O-003) | Existing app or trademark found | Dev | Open |
| R-10 | Visual clutter / readability | 2 | 2 | 4 | Readability rules; density scene tests per biome | Testers miss pickups or enemies | Dev | Open |
| R-11 | Store policy changes (SDK/API levels) | 2 | 2 | 4 | Re-verify at RC; yearly calendar | Google/Apple announcements | Dev | Open |
| R-12 | Godot 4.8 engine bug blocks a feature | 1 | 3 | 3 | Pinned version; minimal repro; upgrade only via a decision | Crash traced to engine | Claude | Open |
| R-13 | Lost signing key or art sources | 1 | 3 | 3 | 3-2-1 backups; Play App Signing | n/a | Dev | Open |
| R-14 | Discoverability (nobody finds the game) | 3 | 2 | 6 | Marketing track from vertical slice: store page, pre-registration, clips, ASO | Pre-registrations < target at beta | Dev | Open |
