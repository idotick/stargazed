extends Node2D

@onready var aries = $Aries

@onready var world : Node2D = get_tree().current_scene.get_node('World')
@onready var player : CharacterBody2D = world.get_node('Player')

@onready var to_emit : Array[RigidBody2D]

func _on_spell_weaver_casted_spell(spells: Array[Line2D]) -> void:
	for spell in spells:
		var s = get(spell.name.to_lower()) as RigidBody2D
		var true_spell = s.duplicate()
		
		true_spell.freeze = false
		true_spell.get_node('CollisionShape2D').disabled = false
		
		true_spell.global_position = player.global_position 
		true_spell.travel_direction = player.prev_direction if player.prev_direction != Vector2.ZERO else Vector2(0, 1)
		
		world.add_child(true_spell)
		true_spell.show()
