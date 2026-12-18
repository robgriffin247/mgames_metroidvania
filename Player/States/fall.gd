class_name PlayerStateFall extends PlayerState

var coyote_time := 0.08
var coyote_timer := 0.0
var fall_gravity_multiplier := 1.165 # Make this small to make low-gravity

var jump_buffer_time := 0.08
# Allows jump to work if pressed just before leaving fall state
var jump_buffer_timer := 0.0

func init() -> void:
	pass

func enter() -> void:
	player.animation_player.play("jump")
	player.animation_player.pause()
	player.gravity_multiplier = fall_gravity_multiplier
	if player.previous_state in [jump, attack]:
		coyote_timer = 0.0
	else:
		coyote_timer = coyote_time
	#player.add_debug_indicator(Color.YELLOW)

	
func exit() -> void:
	player.gravity_multiplier = 1.0
	jump_buffer_timer = 0.0

	

	
func handle_input(event: InputEvent) -> PlayerState:
	if event.is_action_pressed("attack"):
		return attack
	elif event.is_action_pressed("jump"):
		if coyote_timer > 0:
			return jump
		else:
			jump_buffer_timer = jump_buffer_time 
	return next_state


func process(delta: float) -> PlayerState:
	_set_jump_frame()
	coyote_timer -= delta
	jump_buffer_timer -= delta
	return next_state
	
	
func physics_process(_delta: float) -> PlayerState:
	if player.is_on_floor():
		VisualEffects.land_dust(player.position)
		#player.add_debug_indicator(Color.RED)
		if jump_buffer_timer > 0:
			return jump
		return idle
	player.velocity.x = player.direction.x * player.run_speed
	return next_state

func _set_jump_frame() -> void:
	var frame : float = remap(player.velocity.y, 0.0, player.max_fall_velocity, 0.5, 1.0)
	player.animation_player.seek(frame, true)
	return
