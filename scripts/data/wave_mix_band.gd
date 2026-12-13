class_name WaveMixBand
extends Resource
## Enemy mix weights used from `from_wave` until the next band starts.

@export var from_wave: int = 1
@export var weights: Dictionary[StringName, float] = {}


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if from_wave < 1:
		errors.append("from_wave must be >= 1")
	var total: float = 0.0
	for key: StringName in weights:
		if weights[key] < 0.0:
			errors.append("weight for %s must be >= 0" % key)
		total += weights[key]
	if total <= 0.0:
		errors.append("weights must sum to > 0")
	return errors
