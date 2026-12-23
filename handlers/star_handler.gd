extends Node2D

signal cast_spell(stars: Array[RigidBody2D])
signal identify_spell(stars: Array[RigidBody2D])
signal clear_spell
signal on_cooldown
signal finish_spell

@onready var n_stars : int = 0
@onready var captured_stars : Array[RigidBody2D]
@onready var casted : bool = false

func _ready() -> void:
	initiate_stars()

func initiate_stars():
	var stars = get_tree().get_nodes_in_group("Star")
	n_stars = len(stars)
	
	for star in stars:
		star.connect('harnessed', add_star_node)
		star.connect('uncasted', star_release)
		star.connect('casted', end_camera_shake)

func add_star_node(star: RigidBody2D):
	if captured_stars.has(star):
		return
	
	captured_stars.append(star)
	
	identify_spell.emit(captured_stars)

func star_release() -> void:
	get_tree().call_group('Star', 'release')
	
	captured_stars.clear()
	clear_spell.emit()

func _on_spell_weaver_casted_spell(spells: Array[Line2D]) -> void:
	cast_spell.emit(captured_stars)
	on_cooldown.emit()
	$SpellBuffer.start()

func end_camera_shake():
	finish_spell.emit()
