extends Camera2D

@onready var player: CharacterBody2D = get_parent().get_node("Player")

@onready var to_shake : bool = false
@onready var screen_shake : float = 0
@onready var impulse : float = 20

func _process(delta: float) -> void:
	if to_shake:
		screen_shake = move_toward(screen_shake, impulse, 50)
	else:
		screen_shake = move_toward(screen_shake, 0, 100)
	
	self.global_position = player.global_position
	offset = Vector2(randf_range(-screen_shake, screen_shake),
					randf_range(-screen_shake, screen_shake))

func _on_star_handler_cast_spell(stars: Array[RigidBody2D]) -> void:
	to_shake = true

func _on_star_handler_stop_shake() -> void:
	to_shake = false
