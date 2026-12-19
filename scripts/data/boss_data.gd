class_name BossData
extends Resource
## The Boss (D-079): when it comes, its two telegraphed attacks and its second phase.
## Attached to the Boss's EnemyData; values from balance_data.md "Boss" (approved 2026-12-15).

## The Boss opens every wave that is a multiple of this: the last wave of each biome.
@export var every_n_waves: int = 3
## Warning circle on the ground before it appears.
@export var spawn_telegraph_s: float = 1.5
## Normal spawning runs at this rate while the Boss is alive.
@export_range(0.0, 1.0) var spawn_rate_while_alive: float = 0.5
## The walk clip plays at this speed so the planted foot does not slide.
@export var walk_anim_speed: float = 1.0
## Guaranteed rewards on death (with the EnemyData xp and item chance).
@export var coins: int = 20
@export var diamonds: int = 2

@export_group("Slam")
## Slams when the target is this close.
@export var slam_range_px: float = 280.0
## Chain raised overhead, landing ring shown at the hero's position.
@export var slam_windup_s: float = 1.0
@export var slam_radius_px: float = 160.0
## At wave 1; scaled per wave like contact damage.
@export var slam_damage: float = 40.0
## Stands in the impact pose this long.
@export var slam_recover_s: float = 0.5
@export var slam_cooldown_s: float = 4.0

@export_group("Charge")
## Charges when the target is between slam range and this far.
@export var charge_max_px: float = 700.0
## Crouched, horns lowered, direction line shown.
@export var charge_windup_s: float = 0.8
@export var charge_speed: float = 380.0
@export var charge_duration_s: float = 0.6
## Contact damage while charging, at wave 1; scaled per wave.
@export var charge_damage: float = 30.0
@export var charge_cooldown_s: float = 7.0

@export_group("Phase two")
## Below this share of max HP it roars once (invulnerable) and enters phase two.
@export_range(0.0, 1.0) var phase_two_hp_ratio: float = 0.5
@export var roar_s: float = 0.8
@export var phase_two_cooldown_multiplier: float = 0.7


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if every_n_waves < 1:
		errors.append("every_n_waves must be >= 1")
	if spawn_telegraph_s < 0.0 or walk_anim_speed <= 0.0 or coins < 0 or diamonds < 0:
		errors.append("telegraph, coins and diamonds must be >= 0, walk_anim_speed > 0")
	if slam_range_px <= 0.0 or slam_radius_px <= 0.0 or slam_damage < 0.0:
		errors.append("slam range and radius must be > 0, damage >= 0")
	if slam_windup_s < 0.0 or slam_recover_s < 0.0 or slam_cooldown_s < 0.0:
		errors.append("slam times must be >= 0")
	if charge_max_px <= slam_range_px:
		errors.append("charge_max_px must be more than slam_range_px")
	if charge_windup_s < 0.0 or charge_duration_s <= 0.0 or charge_speed <= 0.0:
		errors.append("charge wind-up >= 0, duration and speed > 0")
	if charge_damage < 0.0 or charge_cooldown_s < 0.0 or roar_s < 0.0:
		errors.append("charge damage, cooldown and roar must be >= 0")
	if phase_two_cooldown_multiplier <= 0.0:
		errors.append("phase_two_cooldown_multiplier must be > 0")
	return errors
