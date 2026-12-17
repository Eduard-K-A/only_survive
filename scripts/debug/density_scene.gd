extends Node2D
## Standalone P1 density preview. Run with `godot --path . res://scenes/test_density.tscn`.
## Reuses the real run and its seeded stress mode so sprites, pickups and HUD are measured together.


func _ready() -> void:
	EventBus.debug_stress.emit()


func _process(_delta: float) -> void:
	if Debug.stress_left_s < 0.0:
		EventBus.debug_stress.emit()
