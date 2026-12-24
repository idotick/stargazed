extends Node2D

signal liberate

@onready var world : Node2D = get_tree().current_scene.get_node('World')
@onready var player : CharacterBody2D = world.get_node('Player')

@onready var body_in_aoe : Array[RigidBody2D]

func _on_spell_weaver_casted_spell(spells: Array[Line2D]) -> void:
	for spell in spells:
		get(spell.name.to_lower()).call()

func aries():
	var true_spell = $Aries.duplicate()
		
	true_spell.original = false
	true_spell.freeze = false
	true_spell.get_node('CollisionShape2D').disabled = false
	
	true_spell.global_position = player.global_position
	true_spell.travel_direction = global_position.direction_to(get_global_mouse_position())
	
	for i in [90, 180, 270]:
		var dup_spell = true_spell.duplicate()
		dup_spell.travel_direction = dup_spell.travel_direction.rotated(i * PI/180)
		world.add_child(dup_spell)
		dup_spell.show()
	
	world.add_child(true_spell)
	true_spell.show()

func cancer():
	for i in range(0, 720, 20):
		var r_spell = $Cancer.duplicate()
		var l_spell : RigidBody2D
		
		r_spell.original = false
		r_spell.freeze = false
		r_spell.get_node('CollisionShape2D').disabled = false
		
		r_spell.global_position = player.global_position
		
		l_spell = r_spell.duplicate()
		
		r_spell.travel_direction = Vector2(1, 0).rotated(i * PI/180)
		l_spell.travel_direction = -r_spell.travel_direction
		
		world.add_child(r_spell)
		world.add_child(l_spell)
		r_spell.show()
		l_spell.show()
		await get_tree().create_timer(0.1).timeout

func libra():
	for body in body_in_aoe:
		body.reduce_hp()
	
	$Libra.show()
	await get_tree().create_timer(30).timeout
	$Libra.hide()

func _on_libra_body_entered(body: Node2D) -> void:
	if !body.has_method('reduce_hp'):
		return
	
	if $Libra.is_visible_in_tree():
		body.reduce_hp()
	else:
		body_in_aoe.append(body)

func _on_libra_body_exited(body: Node2D) -> void:
	body_in_aoe.erase(body)
