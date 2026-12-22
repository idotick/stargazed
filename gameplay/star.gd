extends RigidBody2D

signal harnessed(star: RigidBody2D)
signal uncasted
signal casted

const SPEED = 100
const ORBIT_RADIUS = 200

@export var player : CharacterBody2D
@onready var held : bool = false
@onready var captured : bool = false
@onready var placed : bool = false
@onready var recharging : bool = false

func _ready() -> void:
	get_tree().current_scene.get_node('Handlers/StarHandler').on_cooldown.connect(_on_cooldown)

func _physics_process(delta: float) -> void:
	linear_velocity = player.velocity
	
	if held and not captured and Input.is_action_just_pressed('cast'):
		self.remove_from_group('Held_Star')
		harnessed.emit(self)
		captured = true
		placed = true
		held = false
	elif Input.is_action_just_pressed('uncast'):
		uncasted.emit()
		held = false
		placed = false
		
	if held and not placed:
		global_position = get_global_mouse_position()
		
	if held or placed:
		constant_force = Vector2.ZERO
		return
	
	var centripetal = global_position.direction_to(player.global_position)
	var tangent = centripetal.orthogonal()
	
	constant_force = centripetal * (SPEED ** 2)/ORBIT_RADIUS
	linear_velocity += tangent * SPEED

func _on_cooldown():
	recharging = true

func _on_mouse_entered() -> void:
	if recharging and placed:
		return
	
	if not placed and get_tree().get_nodes_in_group('Held_Star').size() == 0:
		self.add_to_group('Held_Star')
		captured = false
		held = true

func cast():
	if not placed:
		return
	
	$CPUParticles2D.emitting = true

func release():
	self.set_collision_mask_value(2, true)
	$CollisionTimer.start()
	
	if self.is_in_group('Held_Star'):
		self.remove_from_group('Held_Star')
	recharging = false
	captured = false
	placed = false
	held = false

func _on_collision_timer_timeout() -> void:
	self.set_collision_mask_value(2, false)

func _on_cpu_particles_2d_finished() -> void:
	casted.emit()
