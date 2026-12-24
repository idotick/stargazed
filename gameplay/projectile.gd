class_name Projectile

extends RigidBody2D

@export var damage : int = 4
@export var speed : float = 500
@export var travel_direction : Vector2
@export var original := true

@onready var notifier := VisibleOnScreenNotifier2D.new()

func _ready() -> void:
	notifier.screen_exited.connect(delete)
	add_child(notifier)

func _physics_process(delta: float) -> void:
	linear_velocity = speed * travel_direction
	$CPUParticles2D.emitting = true

func delete():
	await get_tree().create_timer(2).timeout
	queue_free()
