# Equipment Spec — MVP

> Resolves D-030. Proposed for developer approval (O-005). Numbers are starting values; canonical copies live in `balance_data.md`, then `.tres`.

## Model

- **Slots in data (6):** `weapon`, `head`, `body`, `hands`, `boots`, `accessory`. **Exposed in MVP (4):** weapon, head, body, boots. Hidden slots are never shown and never dropped.
- **Item = `EquipmentData` Resource:** `id`, `slot`, `display_name`, `icon`, `rarity_stats` (per rarity), `salvage_coins` (per rarity).
- **Rarities:** Common, Rare, Epic. Shown by **border shape + label + colour** (never colour alone).
- **Catalogue:** 3 items per exposed slot = **12 items**.
- **One primary stat per slot** keeps cards readable:

| Slot | Stat | Common | Rare | Epic |
|---|---|---|---|---|
| Weapon | +ATK % | +5% | +10% | +18% |
| Head | +Max HP (flat) | +10 | +20 | +35 |
| Body | +DEF (flat) | +1 | +2 | +4 |
| Boots | +Move speed % | +3% | +6% | +10% |

The 3 items in a slot differ by a small secondary stat (e.g. boots: +pickup radius 5% / +XP gain 3% / +regen 0.2 HP/s), same values for all rarities.

## Ownership (no inventory clutter)

- The profile stores **one entry per item id: the highest rarity owned**.
- A drop of an item **already owned at equal or higher rarity** → salvaged into coins (Common 5 / Rare 15 / Epic 40). Show "Salvaged +15" so nothing is silently discarded.
- A drop at **higher rarity** than owned → replaces it (upgrade). If equipped, the equipped item upgrades too.
- Inventory screen = grid of owned items, filter by slot.

## Drops

- Sources: enemy death (`item_chance` per enemy, see balance_data) and wave-clear reward (`item_chance` per wave).
- Roll order (seeded run RNG): chance → slot (uniform over exposed slots) → item (uniform in slot) → rarity (weights 75 / 22 / 3).
- Dropped items appear as a glowing pickup. Collected items go to the **run wallet** (`pending_items`) and are **banked at settlement** with coins and diamonds. Uncollected items are lost when the wave ends? **No**: item pickups persist until collected or the run ends.
- Rare-drop toast is separate from the wave-clear toast (GDD §21.6).

## Equip

- Hub: tap slot → list of owned items for that slot → Equip. Empty slot allowed.
- Equipment stats are applied by `StatAggregator` as a modifier layer: base → permanent upgrades → **equipment** → run upgrades. Percentages are additive within a layer, multiplicative between layers.
- Equipped state is saved immediately (atomic write).

## Tests (required before merge)

- Drop roll distribution over 100k seeded rolls within ±1% of weights.
- Duplicate/lower → coins, higher → upgrade, equal → coins.
- Settlement banks pending items exactly once (shares the `run_id` guard).
- Equip changes Hub stats; unequip restores them; save round-trip keeps equipped ids.
- Load with an unknown item id (removed in a later version) → dropped with a log, no crash.
