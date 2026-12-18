@tool
@icon("uid://dpnt7g87h0hdr")
class_name Breakable extends Node2D

signal destroyed

@export var hp : float = 3.0
@export var fixed_hit_count : bool = false # if hit count matters, not hit strength

@export_category("Particles")
@export var emission_offset : Vector2 = Vector2.ZERO
@export var hit_particles : Array[HitParticleSettings] 
@export var destroy_particles : Array[HitParticleSettings] 

@export_category("Audio")
@export var hit_audio : AudioStream = preload("uid://do3ckaw14hwl7")
@export var destroy_audio : AudioStream = preload("uid://cjiljkh5l6l8f")

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	for c in get_children():
		if c is DamageArea:
			c.damage_taken.connect(_on_damage_taken)
			
	return


func _on_damage_taken(attack_area: AttackArea) -> void:
	if fixed_hit_count:
		hp -= 1.0
	else:
		hp -= attack_area.damage
	
	var pos : Vector2 = global_position + emission_offset
	var dir : Vector2 = Vector2(
		-1 if attack_area.global_position.x > global_position.x else 1,
	 	-1)
	
	if hp > 0:
		Audio.play_spatial_sound(hit_audio, pos)
		for p in hit_particles:
			VisualEffects.hit_particles(pos, dir, p)
	else:
		Audio.play_spatial_sound(destroy_audio, pos)
		for p in destroy_particles:
			VisualEffects.hit_particles(pos, dir, p)
		_clear_static_bodies()
		var tween : Tween = create_tween()
		tween.tween_property(self, "modulate", Color(modulate, 0), 0.3)
		await tween.finished
		queue_free()
	return


func _clear_static_bodies() -> void:
	for c in get_children():
		if c is StaticBody2D:
			c.queue_free()
	return

func _get_configuration_warnings() -> PackedStringArray:
	if _check_for_damage_area() == false:
		return ["Requires damage area node"]
	else:
		return []

func _check_for_damage_area() -> bool:
	for c in get_children():
		if c is DamageArea:
			return true
	return false
