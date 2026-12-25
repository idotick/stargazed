extends Node2D

signal casted_spell(spells: Array[Line2D])

const ACCURACY = 0.50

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
		points.sort()
		draw_polyline(points, '#ffffff', 3)

func identify_constellation(p : Array[Vector2]) -> Array[Line2D]:
	var similarity_factor : float
	var near_matches : Array[Line2D] = []
	var matches : Array[Line2D] = []
	
	print('identifying with ' + str(p.size()) + ' nodes')
	for constellation in constellations:
		var c = constellation as Line2D
		if c.points.size() > p.size():
			continue
		
		near_matches.append(c)
	
	print('near matches (note: only those with >=' + str(ACCURACY) + ' are casted)')
	for nm in near_matches:
		var similarity : float = 0
		for i in range(nm.points.size() - 1):
			similarity += abs(nm.points[i].direction_to(nm.points[i + 1]).dot(p[i].direction_to(p[i + 1])))
		
		var sf : float = similarity/nm.points.size()
		if sf > similarity_factor and sf >= ACCURACY and nm not in matches:
			similarity_factor = sf
			matches.append(nm)
		print(str(nm) + ' with ' + str(sf) + ' similiarity')
	
	return matches

func _on_star_handler_cast_spell(stars: Array[RigidBody2D]) -> void:
	for star in stars:
		if star.global_position in points:
			continue
		points.append(star.global_position)
	
	get_tree().call_group('Star', 'cast')
	queue_redraw()
	get_tree().current_scene.get_node('UI/Label').set_text(str(true_matches))

func _on_star_handler_clear_spell() -> void:
	tentative_points.clear()
	points.clear()
	true_matches.clear()
	queue_redraw()

func _on_star_handler_identify_spell(stars: Array[RigidBody2D]) -> void:
	tentative_points.clear()
	for star in stars:
		if star.global_position in tentative_points:
			continue
		tentative_points.append(star.global_position)
	
	print('\nfinding true matches...')
	true_matches = identify_constellation(tentative_points)
	tentative_points.sort()
	
	print('\nfinding sorted matches...')
	var sorted_matches = identify_constellation(tentative_points)
	for c in sorted_matches:
		if c in true_matches:
			continue
		
		true_matches.append(c)
	
	if true_matches.size() > 0:
		$CastingDelay.start()
	else:
		tentative_points.clear()

func _on_casting_delay_timeout() -> void:
	if true_matches.size() > 0:
		casted_spell.emit(true_matches)
