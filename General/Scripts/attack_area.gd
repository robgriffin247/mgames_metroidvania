@icon("uid://4xu278fqr434")
class_name AttackArea extends Area2D

@export var damage : float = 1.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_body_entered)
	visible = false
	monitorable = false
	monitoring = false
	return


func _on_body_entered(body: Node2D) -> void:
	if body is DamageArea:
		body.take_damage(self)
		# Would be nice to make this responsive to the overlap; so dust appears at the midpoint of the attack areas overlap with damagearea
		#var attack_area_width : float = self.get_child(0).shape.get_rect().size.x
		#var attack_area_position : Vector2 = self.global_position
		#attack_area_position.x += attack_area_width
		#var damage_area_position : Vector2
		#var damage_area_width : float
		#for c in body.get_children():
			#if c is CollisionShape2D:
				#damage_area_position = c.global_position
				#damage_area_width = c.shape.get_rect().size.x
		#var dust_position = attack_area_position
		#dust_position.x = clampf(dust_position.x, damage_area_position.x - (damage_area_width/2), damage_area_position.x + (damage_area_width/2))
		
		
		var pos : Vector2 = self.global_position
		pos.x = body.global_position.x
		VisualEffects.hit_dust(pos)
	return

func activate(duration: float = 0.1) -> void:
	set_active()
	await get_tree().create_timer(duration).timeout
	set_active()
	return

func set_active() -> void:
	monitoring = !(monitoring)
	visible = !(visible)
	return

func flip(dir_x: float) -> void:
	if dir_x > 0:
		scale.x = 1
	elif dir_x < 0: 
		scale.x = -1
	return
