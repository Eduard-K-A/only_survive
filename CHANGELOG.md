# Changelog

All notable changes to ONLY SURVIVE. Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Versioning: [SemVer](https://semver.org/).

## [Unreleased]

### Added
- Data classes (HeroData, WeaponData, EnemyData, WaveTable, WaveMixBand, BiomeData, UpgradeData, PermanentUpgradeData, EquipmentData, RewardTable, BalanceConfig, RunSummary, Stats) and 37 `.tres` files with the approved balance values; validation and formula tests
- GdUnit4 6.2.3 test framework with a sample test suite
- Makefile (`import`, `lint`, `format`, `test`, `smoke`, `check`, `hooks`), gdlint config, pre-commit hook
- GitHub Actions CI: Godot 4.8 headless import, format check, lint, tests, smoke
- Godot 4.8 project skeleton (portrait 1080×1920, Mobile renderer)
- Planning docs: roadmap, decisions, GDD, balance data, equipment spec, architecture, acceptance
- Best-practice process docs: QA, release, risk register, backlog/cut list, legal & store, ledgers
