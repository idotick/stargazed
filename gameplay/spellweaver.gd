extends Node2D

@onready var points : Array[Vector2]

func _draw():
	if len(points) > 1:
		draw_polyline(points, '#ffffff', 3)

func _on_star_handler_cast_spell(stars: Array[RigidBody2D]) -> void:
	for star in stars:
		points.append(star.global_position)
	queue_redraw()

func _on_star_handler_clear_spell() -> void:
	points.clear()
	queue_redraw()
