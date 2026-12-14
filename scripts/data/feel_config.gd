class_name FeelConfig
extends Resource
## Game-feel numbers (roadmap 7.3): hit-stop, shake, squash, damage numbers, haptics.

@export_group("Hit-stop")
## Simulation pause on an elite kill.
@export var hitstop_s: float = 0.06

@export_group("Shake")
## Camera offset at full trauma.
@export var shake_max_px: float = 8.0
## Seconds for full trauma to decay to zero.
@export var shake_decay_s: float = 0.25
## Trauma (0..1) added by each event.
@export var shake_hero_hit: float = 0.6
@export var shake_elite_kill: float = 1.0

@export_group("Squash")
## Peak scale change (0.1 = 10%).
@export var squash_amount: float = 0.1
@export var squash_s: float = 0.12

@export_group("Damage numbers")
@export var damage_number_pool: int = 40
@export var damage_number_rise_s: float = 0.6
@export var damage_number_rise_px: float = 60.0
## Hits on the same enemy within this window add to one number.
@export var damage_number_merge_s: float = 0.15
@export var damage_number_font_size: int = 32

@export_group("Reduced motion")
## How far the hit flash goes towards white with Reduced motion on (1 = full white).
@export var reduced_flash_strength: float = 0.35

@export_group("Haptics")
@export var haptic_ms: int = 30


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if hitstop_s < 0.0 or shake_decay_s <= 0.0 or squash_s <= 0.0:
		errors.append("hitstop_s must be >= 0, shake_decay_s and squash_s > 0")
	if shake_max_px < 0.0 or squash_amount < 0.0 or squash_amount >= 1.0:
		errors.append("shake_max_px must be >= 0 and squash_amount in [0, 1)")
	if damage_number_pool < 1 or damage_number_rise_s <= 0.0 or damage_number_merge_s < 0.0:
		errors.append("damage numbers need pool >= 1, rise_s > 0, merge_s >= 0")
	if reduced_flash_strength < 0.0 or reduced_flash_strength > 1.0:
		errors.append("reduced_flash_strength must be in [0, 1]")
	if haptic_ms < 0:
		errors.append("haptic_ms must be >= 0")
	return errors
