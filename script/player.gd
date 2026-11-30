extends CharacterBody2D

@export var speed:float = 150.0
@export var jump_speed:float = -500.0

@onready var visual: Node2D = $visual
@onready var anim: AnimationPlayer = $visual/AnimationPlayer
@onready var interact_area:Area2D = $InteractArea
@onready var hold_point:Marker2D = $visual/body/HoldPoint

var held_item:Area2D = null

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

func _process(delta:float)->void:
	
	if not is_on_floor():
		velocity.y += gravity*delta
	
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_speed
			
	var dir := Input.get_axis("walk_left","walk_right")
	velocity.x = dir*speed
	
	if dir!=0:
		visual.scale.x = sign(dir)
		anim.play("walk")
	else:
		anim.play("idle")
		
	move_and_slide()
	
func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		_interact_pressed()
	elif event.is_action_released("interact"):
		_interact_released()
		
func _interact_pressed():
	var nearest_object = _get_nearest()
	if held_item:
		if nearest_object.is_in_group("placeable"):
			_place_item(held_item,nearest_object)
			return
		else:
			return
	if nearest_object != null:
		if nearest_object.is_in_group("pickable"):
			_pick_up(nearest_object)
		elif nearest_object.is_in_group("placeable"):
			if nearest_object.has_item:
				var item = nearest_object._release_item()
				_pick_up(item)
				
		
func _interact_released():
	pass
		
func _get_nearest():
	var nearest_item = null
	var nearest_dist = INF
	
	for item in interact_area.get_overlapping_areas():
		var dist = global_position.distance_to(item.global_position)
		if dist < nearest_dist:
			nearest_dist = dist
			nearest_item = item
	
	print(nearest_item)
	return nearest_item
	
func _pick_up(item):
	held_item = item
	item.is_held = true
	
	if item.get_parent() != null:
		item.get_parent().remove_child(item)
	hold_point.add_child(item)
	
	item.position = Vector2.ZERO
	item.visible = true

	item.set_deferred("monitoring", false)
	item.set_deferred("monitorable", false)
	
func _place_item(item,target):
	held_item = null
	item.is_held = false
	
	if item.get_parent() != null:
		item.get_parent().remove_child(item)
	target._receive_item(item)
	
