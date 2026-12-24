extends Node2D

signal casted_spell(spells: Array[Line2D])

const ACCURACY = 0.6

@onready var constellations : Array[Line2D]
@onready var tentative_points : Array[Vector2]
@onready var points : Array[Vector2]

@onready var true_matches : Array[Line2D] = []

func _ready() -> void:
	for child in get_children():
		if child is Line2D:
			constellations.append(child)

func _draw():
	if len(points) > 1:
		draw_polyline(points, '#ffffff', 3)

func identify_constellation(p : Array[Vector2]) -> Array[Line2D]:
	var similarity_factor : float
	var near_matches : Array[Line2D]
	var matches : Array[Line2D]
	
	for constellation in constellations:
		var c = constellation as Line2D
		if c.points.size() != p.size():
			continue
		
		near_matches.append(c)
	
	for nm in near_matches:
		var similarity : float = 0
		for i in range(p.size() - 1):
			similarity += abs(nm.points[i].direction_to(nm.points[i + 1]).dot(p[i].direction_to(p[i + 1])))
		
		var sf = similarity/p.size()
		if sf > similarity_factor and sf >= ACCURACY and nm not in matches:
			similarity_factor = sf
			matches.append(nm)
	
	return matches

func _on_star_handler_cast_spell(stars: Array[RigidBody2D]) -> void:
	for star in stars:
		points.append(star.global_position)
	
	get_tree().call_group('Star', 'cast')
	points.sort()
	queue_redraw()
	get_tree().current_scene.get_node('UI/Label').set_text(str(identify_constellation(points)))

func _on_star_handler_clear_spell() -> void:
	tentative_points.clear()
	points.clear()
	true_matches.clear()
	queue_redraw()

func _on_star_handler_identify_spell(stars: Array[RigidBody2D]) -> void:
	for star in stars:
		tentative_points.append(star.global_position)
	
	tentative_points.sort()
	true_matches = identify_constellation(tentative_points)
	if true_matches.size() > 0:
		$CastingDelay.start()
	else:
		tentative_points.clear()

func _on_casting_delay_timeout() -> void:
	if true_matches.size() > 0:
		casted_spell.emit(true_matches)
