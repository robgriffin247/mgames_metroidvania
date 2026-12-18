class_name TestDummy extends Node2D

@export var particles : Array[HitParticleSettings]
@export var base_wobble_angle : float = 4.0
@export var wobble_speed : float = 0.1
var wobble_count : int = 0
var tween : Tween

@onready var body_sprite: Sprite2D = $BodySprite
@onready var damage_area: DamageArea = $DamageArea

func _ready() -> void:
	damage_area.damage_taken.connect(_on_damage_taken)
	return

func _on_damage_taken(attack_area: AttackArea) -> void:
	var dir : Vector2 = Vector2.ZERO 
	dir.x = 1.0 if attack_area.global_position.x < global_position.x else -1.0
	var pos : Vector2 = global_position + Vector2(0, -30)
	for p in particles:
		VisualEffects.hit_particles(pos, dir, p)
	wobble_count = 5
	wobble(dir, )
	return

func wobble(dir: Vector2) -> void:
	if tween:
		tween.kill()
	tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_QUAD)
	tween.tween_property(
		body_sprite,
		"rotation_degrees",
		base_wobble_angle * wobble_count * dir.x,
		wobble_speed * 0.5
	)
	
	while wobble_count > 0:
		dir.x *= -1
		wobble_count -= 1
		tween.tween_property(
			body_sprite,
			"rotation_degrees",
			base_wobble_angle * wobble_count * dir.x,
			wobble_speed
		)
	return
