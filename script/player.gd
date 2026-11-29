extends CharacterBody2D

@export var speed:float = 150.0

@onready var visual: Node2D = $visual
@onready var anim: AnimationPlayer = $visual/AnimationPlayer

func _process(delta:float)->void:
	var dir := Input.get_axis("walk_left","walk_right")
	velocity.x = dir*speed
	
	if dir!=0:
		visual.scale.x = sign(dir)
		anim.play("walk")
	else:
		anim.play("idle")
		
	move_and_slide()
