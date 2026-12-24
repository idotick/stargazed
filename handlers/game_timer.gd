extends Node2D

@onready var time_start : float = Time.get_unix_time_from_system()
@onready var UI : Label = get_tree().current_scene.get_node('UI/Time')

func _physics_process(delta: float) -> void:
	UI.text = '%02d:%02d' % [get_minutes(), get_seconds()]

func get_minutes() -> int:
	var curr_time : float = Time.get_unix_time_from_system()
	return int((curr_time - time_start) / 60)
	
func get_seconds() -> int:
	var curr_time : float = Time.get_unix_time_from_system()
	return int(fmod((curr_time - time_start), 60.0))
