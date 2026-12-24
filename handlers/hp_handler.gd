extends Node2D

@onready var UI : Label = get_tree().current_scene.get_node('UI/HP')

func _on_player_hp_changed(hp: int) -> void:
	UI.text = str(hp)
