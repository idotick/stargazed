extends Node2D

const SPAWN_RADIUS = 100

@onready var RNG := RandomNumberGenerator.new()

@onready var world : Node2D = get_tree().current_scene.get_node('World')
@onready var camera : Camera2D = get_tree().current_scene.get_node('World/Camera')

@onready var camera_start : Vector2
@onready var camera_end : Vector2

@onready var enemy_types : Array[RigidBody2D]

func _ready():
	for child in get_children():
		if child is Enemy:
			enemy_types.append(child)

func _physics_process(delta: float):
	camera_start = camera.global_position - get_viewport_rect().size / (2 * camera.zoom)
	camera_end = camera.global_position + get_viewport_rect().size / (2 * camera.zoom)

func _on_timer_timeout():
	RNG.randomize()
	var enemy : RigidBody2D = enemy_types.pick_random().duplicate()
	
	enemy.set_collision_state(false)
	enemy.add_to_group('Enemy')
	enemy.sleeping = false
	enemy.freeze = false
	enemy.z_index = 5
	
	var is_horizontal = bool([0, 1].pick_random())
	var direction = Vector2([-1, 1].pick_random(), [-1, 1].pick_random())
	
	if direction.x < 0 and is_horizontal:
		enemy.global_position.x = RNG.randf_range(camera_start.x - SPAWN_RADIUS, camera_start.x)
		enemy.global_position.y = RNG.randf_range(camera_start.y - SPAWN_RADIUS, camera_end.y + SPAWN_RADIUS)
	elif direction.x > 0 and is_horizontal:
		enemy.global_position.x = RNG.randf_range(camera_end.x, camera_end.x + SPAWN_RADIUS)
		enemy.global_position.y = RNG.randf_range(camera_start.y - SPAWN_RADIUS, camera_end.y + SPAWN_RADIUS)
	elif direction.y < 0 and not is_horizontal:
		enemy.global_position.x = RNG.randf_range(camera_start.x - SPAWN_RADIUS, camera_end.x + SPAWN_RADIUS)
		enemy.global_position.y = RNG.randf_range(camera_start.y - SPAWN_RADIUS, camera_start.y)
	elif direction.y > 0 and not is_horizontal:
		enemy.global_position.x = RNG.randf_range(camera_start.x - SPAWN_RADIUS, camera_end.x + SPAWN_RADIUS)
		enemy.global_position.y = RNG.randf_range(camera_end.y, camera_end.y + SPAWN_RADIUS)
	
	world.add_child(enemy)
	enemy.show()
	$Timer.wait_time = RNG.randf_range(0.1, 5)
