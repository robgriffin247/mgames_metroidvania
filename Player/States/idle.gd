class_name PlayerStateIdle extends PlayerState



func init() -> void:
	return

func enter() -> void:
	player.animation_player.play("idle")
	return

	
func exit() -> void:
	return
	

func handle_input(event: InputEvent) -> PlayerState:
	if event.is_action_pressed("attack"):
		return attack
	elif event.is_action_pressed("jump"):
		return jump
	return next_state


func process(_delta: float) -> PlayerState:
	if player.direction.x != 0:
		return run
	elif player.direction.y > 0.5:
		return crouch
	return next_state
	
	
func physics_process(_delta: float) -> PlayerState:
	player.velocity.x = 0.0
	if !player.is_on_floor():
		return fall
	return next_state
