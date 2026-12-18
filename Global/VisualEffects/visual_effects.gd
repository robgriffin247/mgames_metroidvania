# VisualEffects
extends Node

signal shook_camera(strength: float)

const DUST_EFFECT = preload("uid://c4vkoedw020b8")
const HIT_PARTICLES = preload("uid://d10hx33h2qqoa")

# Creates instance of new dust effect and return it to other functions
func _create_dust_effect(pos: Vector2) -> DustEffect:
	var dust : DustEffect = DUST_EFFECT.instantiate()
	add_child(dust)
	dust.global_position = pos
	return dust

func jump_dust(pos: Vector2) -> void:
	var dust : DustEffect = _create_dust_effect(pos)
	dust.start(DustEffect.TYPE.JUMP)
	return
	
func land_dust(pos: Vector2) -> void:
	var dust : DustEffect = _create_dust_effect(pos)
	dust.start(DustEffect.TYPE.LAND)
	return
	
func hit_dust(pos: Vector2) -> void:
	var dust : DustEffect = _create_dust_effect(pos)
	dust.start(DustEffect.TYPE.HIT)
	return

func hit_particles(pos: Vector2, dir: Vector2, settings: HitParticleSettings) -> void:
	var particles : HitParticles = HIT_PARTICLES.instantiate()
	add_child(particles)
	particles.global_position = pos
	particles.start(dir, settings)
	return

func camera_shake(strength : float = 1.0) -> void:
	shook_camera.emit(strength)
	return
