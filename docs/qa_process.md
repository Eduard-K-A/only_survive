# QA Process

Owner: Dev · Last reviewed: 2026-12-13 · Practices: BP-60 to BP-64

## Severity (impact) × Priority (urgency)

| Severity | Definition | Examples |
|---|---|---|
| **S1 Blocker** | Crash, freeze, data loss or duplication, cannot progress, store rejection risk | Currency duplicated; app crashes on Results |
| **S2 Critical** | Core feature broken, no workaround | Level-up shows 2 cards; timer stops |
| **S3 Major** | Feature broken, but a workaround exists, or a big feel or readability problem | Joystick drifts; pickups invisible on Graveyard |
| **S4 Minor** | Small functional or visual issue | Text clipped on one screen size |
| **S5 Polish** | Cosmetic, nice to have | Toast easing feels stiff |

Priority: **P1** fix now · **P2** fix this phase · **P3** backlog.
Rules: S1 is always P1 and stops feature work. From P7 onward, no S1/S2 may be open at a gate.

## Bug report (template in `.github/ISSUE_TEMPLATE/bug.md`)

Title (what + where) · Build number · Device + OS · Seed · Steps (numbered) · Expected · Actual · Frequency (always / x of 10) · Evidence (video or screenshot, log) · Severity proposed.

## Triage

- Up to P6: weekly, together with the device check.
- P7 to P9: daily, 15 minutes. Label `sev:S1–S5`, `prio:P1–P3`, `area:<system>`.
- Every fix: a failing regression test first (BP-33), and the fix notes "Fixes #id".
- **Won't fix** needs a reason recorded in the issue.

## Manual smoke checklist (about 15 min; before every build sent to anyone)

1. Fresh install → launches to Hub with no errors.
2. Play → move → shoot → kill → collect XP and coin.
3. Level up → choose a card → stat changes.
4. Pause during level-up → Resume → same cards.
5. Survive past wave 3 → wave toast once → biome changes at wave 4.
6. Die → Results → Bank → Hub wallet increased once.
7. Buy a permanent upgrade → force-quit → relaunch → still owned, wallet correct.
8. Equip an item → Hub stats change → relaunch → still equipped.
9. Settings: change volume and joystick side → relaunch → kept.
10. Background the app mid-wave for 30 s → return → paused, no time lost.
11. No placeholder (`_ph`) assets visible; no debug overlay in release builds.

## Interruption test script (roadmap 7.5; run on a phone before each release)

Start a run, play 10 s, then for each row interrupt, wait 10 s and come back. Expected for every
row: the pause menu is open, wave time did not move, any level-up cards are still there after
Resume, sound was muted while away, and leaving the run banks once.

| # | Interruption | How (emulator) | Emulator 2026-12-14 |
|---|---|---|---|
| 1 | Home, then back | `adb shell input keyevent 3`, reopen | Pauses ✅ |
| 2 | Screen off / lock | `adb shell input keyevent 26`, unlock | Pauses ✅ |
| 3 | Notification shade | `adb shell cmd statusbar expand-notifications` | Pauses ✅ (focus watch) |
| 4 | Incoming call, ringing banner | `adb emu gsm call 5551234` | Keeps running (see below) |
| 5 | Call answered | Tap Answer on a phone | Phone only: the call screen should pause |
| 6 | Alarm / timer | Clock app timer of 10 s | Phone only |

Row 3: Godot reports only Android pause/resume, so `WindowFocusWatch` asks the activity for
window focus 4× a second. Row 4: Android leaves focus on the game while a call banner rings
(`dumpsys window` shows the game focused), so nothing can detect it without phone-state access;
the player can still tap Answer or Pause. On the emulator, `gsm accept` opens no call screen, so
row 5 must be checked on a phone.



Placeholder files use the suffix `_ph` (`enm_chaser_ph.png`). A CI script fails release exports if any `_ph` asset is referenced.
