# Release & Source-Control Process

Owner: Dev · Last reviewed: 2026-12-13 · Practices: BP-30, BP-31, BP-41, BP-84, BP-85

## Branching (trunk-based)

- `main`: always releasable and green on CI. Protected: PR required, CI required, no force-push.
- `feature/<issue>-<slug>`: short-lived (≤ 2–3 days), squash-merged.
- `claude/*`: agent working branches, merged through PRs like any feature branch.
- `release/1.0`: cut at RC (code freeze); hotfixes go to `hotfix/<slug>` → release branch → back-merge to main.

## Commits (Conventional Commits)

`<type>(<scope>): <summary>`. Types: `feat`, `fix`, `test`, `docs`, `chore`, `perf`, `refactor`, `art`, `audio`, `balance`, `ci`.
Example: `feat(spawner): add off-screen spawn ring with live cap`.
Commits are authored by the developer. **No AI co-author or contributor trailers.**

## Versioning

- **Semantic Versioning** `MAJOR.MINOR.PATCH` is the player-visible version (`1.0.0` at launch; `1.0.1` hotfix; `1.1.0` content update).
- **Build number**: one integer that always goes up, shared by Android `versionCode` and iOS `CFBundleVersion`. CI stamps it, and it is shown on the Results and Settings screens for bug reports.
- Pre-release tags: `v0.3.0-graybox`, `v0.5.0-slice`, `v0.8.0-alpha`, `v0.9.0-beta.N`, `v1.0.0-rc.N`, `v1.0.0`.

## Changelog

`CHANGELOG.md` uses Keep a Changelog headings (Added / Changed / Fixed / Removed). Update it in the same PR as the change. Player-facing release notes are written from it.

## Release checklist (every external build)

1. CI green on the tagged commit.
2. QA smoke checklist (qa_process.md) on 1 Android + 1 iPhone.
3. Version and build number bumped; CHANGELOG updated; tag pushed.
4. Release export preset: debug stripped, no `_ph` assets, correct signing.
5. Symbols uploaded (Play) / dSYM archived (iOS).
6. Store track: internal → closed → production with staged rollout (5 → 20 → 50 → 100%).
7. Rollback plan: halt rollout; hotfix from the tag. Players cannot downgrade, so **never ship a save-schema change without a tested migration**.

## Keys & backups (3-2-1)

- Android **upload keystore** and passwords, Apple certificates and profiles: **never in Git**. Store them in a password manager **and** on an encrypted offline drive. Document recovery in a private note.
- Enable **Play App Signing** so a lost upload key can be reset.
- Art sources: GitHub LFS (copy 1) + local Mac (copy 2) + external drive or cloud backup (copy 3, off-site).
