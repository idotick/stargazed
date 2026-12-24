class_name TrackingProjectile

extends Projectile

@onready var buffering := false

func _ready() -> void:
	linear_velocity = speed * travel_direction
	buffering = true
	await get_tree().create_timer(1).timeout
	buffering = false

func _physics_process(delta: float) -> void:
	if get_tree().get_nodes_in_group('Enemy').size() <= 0 or buffering:
		return
	
	var closest_enemy : RigidBody2D
	var distance : float = INF
	
	for enemy in get_tree().get_nodes_in_group('Enemy'):
		if global_position.distance_to(enemy.global_position) < distance:
			closest_enemy = enemy
	
	linear_velocity = speed * global_position.direction_to(closest_enemy.global_position)
	$CPUParticles2D.emitting = true

func delete():
	await get_tree().create_timer(1).timeout
	queue_free()
