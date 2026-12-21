extends RigidBody2D

signal harnessed(star: RigidBody2D)
signal uncasted

const SPEED = 200
const ORBIT_RADIUS = 200

@export var player : CharacterBody2D
@onready var frozen : bool = false
@onready var placed : bool = false
@onready var mouse_over : bool = false
@onready var recharging : bool = false
@onready var essense_harnessed : bool = false

func _ready() -> void:
	get_tree().current_scene.get_node('Handlers/StarHandler').on_cooldown.connect(_on_cooldown)

func _physics_process(delta: float) -> void:
	linear_velocity = player.velocity
	
	if frozen and mouse_over and not essense_harnessed and Input.is_action_just_pressed('cast'):
		global_position = get_global_mouse_position()
		essense_harnessed = true
		harnessed.emit(self)
		placed = true
	elif Input.is_action_just_pressed('uncast'):
		uncasted.emit()
		
	if frozen and mouse_over and not placed:
		global_position = get_global_mouse_position()
		
	if frozen:
		constant_force = Vector2.ZERO
		return
	
	var centripetal = global_position.direction_to(player.global_position)
	var tangent = centripetal.orthogonal()
	
	constant_force = centripetal * (SPEED ** 2)/ORBIT_RADIUS
	linear_velocity += tangent * SPEED

func _on_cooldown():
	recharging = true

func _on_mouse_entered() -> void:
	if recharging:
		return
		
	essense_harnessed = false
	mouse_over = true
	frozen = true
	placed = false

func release():
	recharging = false
	essense_harnessed = false
	mouse_over = false
	frozen = false
