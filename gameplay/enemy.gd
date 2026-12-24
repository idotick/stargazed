extends RigidBody2D

@export var max_hp : int = 8
@export var damage : int = 2
@export var speed : float = 50

@onready var player : CharacterBody2D = get_tree().current_scene.get_node('World/Player')

@onready var health : int = max_hp:
	set(value):
		health = clampi(value, 0, max_hp)
		$ProgressBar.value = health
	get():
		return health

func _ready() -> void:
	$ProgressBar.max_value = max_hp
	$ProgressBar.value = health

func _physics_process(delta: float) -> void:
	var target = global_position.direction_to(player.global_position)
	linear_velocity = target * speed

func _on_hurtbox_body_entered(body: Node2D) -> void:
	health -= body.damage
	$AnimationPlayer.play("hurt")
	if health <= 0:
		queue_free()
