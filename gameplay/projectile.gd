class_name Projectile

extends RigidBody2D

@export var speed : float = 250
@export var particle_speed : float = 980
@export var travel_direction : Vector2

func _physics_process(delta: float) -> void:
	linear_velocity = speed * travel_direction
	$CPUParticles2D.gravity = -travel_direction * particle_speed
	$CPUParticles2D.emitting = true
