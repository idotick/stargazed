extends Node2D

signal casted_spell()

@onready var constellations : Array[Node]
@onready var tentative_points : Array[Vector2]
@onready var points : Array[Vector2]

func _ready() -> void:
	constellations = get_children()

func _draw():
	if len(points) > 1:
		draw_polyline(points, '#ffffff', 3)

func identify_constellation(p : Array[Vector2]) -> Line2D:
	var similarity_factor : float
	var near_matches : Array[Line2D]
	var true_match : Line2D
	
	for constellation in constellations:
		var c = constellation as Line2D
		if c.points.size() != p.size():
			continue
		
		near_matches.append(c)
	
	for nm in near_matches:
		var similarity : float = 0
		for i in range(p.size() - 1):
			similarity += nm.points[i].direction_to(nm.points[i + 1]).dot(p[i].direction_to(p[i + 1]))
		
		var sf = similarity/p.size()
		if sf > similarity_factor and sf >= 0.45:
			similarity_factor = sf
			true_match = nm
	
	print('Matched to ' + str(true_match) + ' with similarity factor of ' + str(similarity_factor))
	return true_match

func _on_star_handler_cast_spell(stars: Array[RigidBody2D]) -> void:
	for star in stars:
		points.append(star.global_position)
	queue_redraw()
	get_tree().current_scene.get_node('UI/Label').set_text(str(identify_constellation(points)))

func _on_star_handler_clear_spell() -> void:
	points.clear()
	queue_redraw()

func _on_star_handler_identify_spell(stars: Array[RigidBody2D]) -> void:
	for star in stars:
		tentative_points.append(star.global_position)
	
	if identify_constellation(tentative_points) is Line2D:
		casted_spell.emit()
	else:
		tentative_points.clear()
