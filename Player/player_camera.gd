class_name PlayerCamera extends Camera2D

var shake_strength : float = 0.0
@export var shake_decay_rate : float = 5.0
@export var max_shake_offset : float = 16.0

func _ready() -> void:
	VisualEffects.shook_camera.connect(_on_shook_camera)
	return

func _process(delta: float) -> void:
	offset = Vector2(
		randf_range(-shake_strength, shake_strength),
		randf_range(-shake_strength, shake_strength)
	)
	shake_strength = lerp(shake_strength, 0.0, shake_decay_rate * delta)
	return

func _on_shook_camera(strength: float) -> void:
	shake_strength = clampf(strength, 0.0, max_shake_offset)
	return
