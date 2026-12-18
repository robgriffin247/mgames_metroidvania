@icon("uid://d3yh5114hvlk3")
class_name DamageArea extends Area2D

signal damage_taken(attack_area)

@export var audio : AudioStream

func take_damage(attack_area: AttackArea) -> void:
	damage_taken.emit(attack_area)
	if audio:
		Audio.play_spatial_sound(audio, self.global_position)
	return

func make_invulnerable(duration: float = 1.0) -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	await get_tree().create_timer(duration).timeout
	process_mode = Node.PROCESS_MODE_INHERIT
	return
