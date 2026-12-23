extends RigidBody2D

@export var speed : float = 50

@onready var player : CharacterBody2D = get_tree().current_scene.get_node('World/Player')

func _physics_process(delta: float) -> void:
	var target = global_position.direction_to(player.global_position)
	
	linear_velocity = target * speed

func _on_hurtbox_body_entered(body: Node2D) -> void:
	queue_free()
