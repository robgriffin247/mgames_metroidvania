class_name DustEffect extends Sprite2D

enum TYPE {JUMP, LAND, HIT}

@onready var animation_player: AnimationPlayer = %AnimationPlayer

func start(type: TYPE) -> void:
	var animation_name : String = "jump"
	match type:
		TYPE.JUMP:
			position.y -= 14
		TYPE.LAND:
			position.y -= 14
			animation_name = "land"
		TYPE.HIT:
			animation_name = "hit"
			rotation_degrees = randi_range(0,3) * 90
	animation_player.play(animation_name)
	await animation_player.animation_finished
	self.queue_free()
	return
