extends Node2D

signal cast_spell(stars: Array[RigidBody2D])
signal clear_spell
signal on_cooldown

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

func add_star_node(star: RigidBody2D):
	if captured_stars.has(star):
		return
	
	captured_stars.append(star)
	if len(captured_stars) == n_stars:
		cast_spell.emit(captured_stars)
		on_cooldown.emit()
		$SpellBuffer.start()

func star_release() -> void:
	for star in captured_stars:
		star.release()
	
	captured_stars.clear()
	clear_spell.emit()
