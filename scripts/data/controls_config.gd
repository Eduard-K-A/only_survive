class_name ControlsConfig
extends Resource
## Touch controls (balance_data.md "Controls", D-020). Sizes are px at 1080 wide.

@export var joystick_radius_px: float = 160.0
## Fraction of the radius that gives no movement.
@export_range(0.0, 0.9) var dead_zone: float = 0.15
## Bottom part of the safe area where a thumb press starts the joystick.
@export_range(0.1, 1.0) var zone_height_fraction: float = 0.4
## Allowed range of the player's joystick_size setting.
@export var size_min: float = 0.75
@export var size_max: float = 1.5


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if joystick_radius_px <= 0.0:
		errors.append("joystick_radius_px must be > 0")
	if dead_zone < 0.0 or dead_zone >= 1.0:
		errors.append("dead_zone must be in [0, 1)")
	if zone_height_fraction <= 0.0 or zone_height_fraction > 1.0:
		errors.append("zone_height_fraction must be in (0, 1]")
	if size_min <= 0.0 or size_max < size_min:
		errors.append("size range is invalid")
	return errors
