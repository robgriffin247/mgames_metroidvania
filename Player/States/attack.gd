class_name PlayerStateAttack extends PlayerState

const AUDIO_ATTACK = preload("uid://cqf11uf2i7w56")

@export var combo_time_window : float = 0.2
@export var speed : float = 150.0

var timer : float = 0.0
var combo : int = 0
@onready var attack_sprite: Sprite2D = $"../../Sprite2D/AttackSprite2D"

func init() -> void:
	attack_sprite.visible = false
	pass

func enter() -> void:
	_start_attack()
	player.animation_player.animation_finished.connect(_on_animation_finished)
	return

	
func exit() -> void:
	next_state = null
	attack_sprite.visible = false
	timer = 0
	combo = 0
	player.animation_player.animation_finished.disconnect(_on_animation_finished)
	pass
	

func handle_input(event: InputEvent) -> PlayerState:
	if event.is_action_pressed("attack"):
		timer = combo_time_window
	return next_state


func process(delta: float) -> PlayerState:
	timer -= delta
	return next_state
	
	
func physics_process(_delta: float) -> PlayerState:
	player.velocity.x = player.direction.x * speed
	return next_state


func _on_animation_finished(_animation_name: String) -> void:
	_end_attack()
	return

func _start_attack() -> void:
	var animation_name : String = "attack"
	if combo > 0:
		animation_name += "_2"
	player.animation_player.play(animation_name)
	player.attack_area.activate()
	Audio.play_spatial_sound(AUDIO_ATTACK, player.global_position)
	return

func _end_attack() -> void:
	if timer > 0:
		combo = wrapi(combo + 1, 0, 2) # This allows values of 0 or 1
		_start_attack()
	else:
		if player.is_on_floor():
			next_state = idle
		else:
			next_state = fall
	return
