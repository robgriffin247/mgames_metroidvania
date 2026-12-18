class_name Player extends CharacterBody2D

const JUMP_INDICATOR = preload("uid://dkb3bgq33xpsd")

#region /// Exports
@export_range(1.0, 1000.0, 1.0) var run_speed := 190.0
@export_range(1.0, 1000.0, 1.0) var jump_velocity := 470.0
@export var max_fall_velocity := 600.0
#endregion


#region /// State machine variables
var states : Array[PlayerState]
var current_state : PlayerState :
	get: return states[0]
var previous_state : PlayerState :
	get: return states[1]		
#endregion

#region /// Onready Variables
@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_stand: CollisionShape2D = $CollisionStand
@onready var collision_crouch: CollisionShape2D = $CollisionCrouch
@onready var one_way_platform_shape_cast: ShapeCast2D = $OneWayPlatformShapeCast
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var attack_area: AttackArea = %AttackArea
@onready var attack_sprite: Sprite2D = $Sprite2D/AttackSprite2D
#endregion

#region /// Standard variables
var direction := Vector2.ZERO
var gravity_multiplier := 1.0

var _floor_snap_length := 3.0
#endregion

#region /// Player Stats
var hp : float = 20.0 : 
	set(value):
		hp = clampf(value, 0.0, max_hp)
		MessageBus.player_health_changed.emit(hp, max_hp)
		
var max_hp : float = 20.0 : 
	set(value):
		max_hp = clampf(value, 20.0, value)
		hp = clampf(hp, 0.0, max_hp)
		MessageBus.player_health_changed.emit(hp, max_hp)
		
var abilities : Dictionary = {
	"dash" : false,
	"double_jump" : false,
	"ground_slam" : false,
	"morph_roll" : false
}
#endregion

var saved_layer : int = 16

func _ready() -> void:
	if get_tree().get_first_node_in_group("Player") != self:
		self.queue_free()
	self.floor_snap_length = _floor_snap_length
	initialise_states()
	self.call_deferred("reparent",get_tree().root)
	MessageBus.player_health_changed.emit(hp, max_hp)
	MessageBus.player_healed.connect(_on_player_healed)
	MessageBus.return_to_title_screen.connect(queue_free)
	saved_layer = collision_layer
	SceneManager.load_scene_started.connect(_on_load_scene_started)
	SceneManager.load_scene_finished.connect(_on_load_scene_finished)
	return

func _on_load_scene_started() -> void:
	saved_layer = collision_layer
	set_deferred("collision_layer", 0)
	return

func _on_load_scene_finished() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	set_deferred("collision_layer", saved_layer)
	return

func _process(delta: float) -> void:
	update_direction()
	change_state(current_state.process(delta))

func _physics_process(delta: float) -> void:
	velocity.y += get_gravity().y * delta * gravity_multiplier
	velocity.y = clampf(velocity.y, -1000.0, max_fall_velocity)
	move_and_slide()
	change_state(current_state.physics_process(delta))

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_released("jump") and velocity.y < 0:
		velocity.y *= 0.75
		
	elif event.is_action_pressed("interact"):
		MessageBus.player_interacted.emit(self)
	
	elif event.is_action_pressed("pause"):
		get_tree().paused = true
		var pause_menu : PauseMenu = load("uid://esus7kwhwn28").instantiate()
		add_child(pause_menu)
		return
		
	change_state(current_state.handle_input(event))
	
	

func initialise_states() -> void:
	states = []

	# gather
	for child in $States.get_children():
		if child is PlayerState:
			states.append(child)
			child.player = self
	if states.size()==0:
		return
	
	# initialise
	for state in states:
		state.init()

	# set current
	change_state(current_state)
	current_state.enter()
	$Debugs/StateLabel.text = current_state.name
	pass

func change_state(new_state : PlayerState) -> void:
	if new_state==null:
		return
	if new_state==current_state:
		return
	if current_state:
		current_state.exit()
	
	states.push_front(new_state)
	current_state.enter()	
	$Debugs/StateLabel.text = current_state.name
	states.resize(3)


func update_direction() -> void:
	var previous_direction : Vector2 = direction
	var x_axis := Input.get_axis("left", "right")
	var y_axis := Input.get_axis("up", "down")
	direction = Vector2(x_axis, y_axis)
	
	if previous_direction.x != direction.x:
		attack_area.flip(direction.x)
		if direction.x < 0:
			sprite.flip_h = true
			attack_sprite.flip_h = true
			attack_sprite.position.x = -abs(attack_sprite.position.x)
		elif direction.x > 0:
			sprite.flip_h = false
			attack_sprite.flip_h = false
			attack_sprite.position.x = abs(attack_sprite.position.x)
			
	return

func add_debug_indicator(color: Color = Color.RED) -> void:
	var d : Node2D = JUMP_INDICATOR.instantiate()
	get_tree().root.add_child(d)
	d.global_position = global_position
	d.modulate = color
	await get_tree().create_timer(3.0).timeout
	d.queue_free()


func _on_player_healed(amount: float) -> void:
	hp += amount
