extends Node2D

const SPAWN_RADIUS = 100

@onready var RNG := RandomNumberGenerator.new()

@onready var enemy_scene : PackedScene = preload("res://gameplay/enemy.tscn")
@onready var world : Node2D = get_tree().current_scene.get_node('World')
@onready var camera : Camera2D = get_tree().current_scene.get_node('World/Camera')

var camera_start : Vector2
var camera_end : Vector2

func _physics_process(delta: float) -> void:
	camera_start = camera.global_position - get_viewport_rect().size / (2 * camera.zoom)
	camera_end = camera.global_position + get_viewport_rect().size / (2 * camera.zoom)

func _on_timer_timeout() -> void:
	RNG.randomize()
	var enemy : RigidBody2D = enemy_scene.instantiate()
	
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
	$Timer.wait_time = RNG.randf_range(0.1, 5)
