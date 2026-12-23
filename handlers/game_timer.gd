extends Node2D

@onready var UI : Label = get_tree().current_scene.get_node('UI/Time')

# Called when the node enters the scene tree for the first time.
func _physics_process(delta: float) -> void:
	UI.text = '%02d:%02d' % [get_minutes(), get_seconds()]

func get_minutes() -> int:
	return int($Timer.time_left / 60)
	
func get_seconds() -> int:
	return int(fmod($Timer.time_left, 60.0))
