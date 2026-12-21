extends CharacterBody2D

signal casted

@onready var animation_tree: AnimationTree = $AnimationTree

const SPEED = 150.0

@onready var prev_direction : Vector2
@onready var direction : Vector2
@onready var attack_direction : Vector2

@onready var attack_frame : float
@onready var attack_duration := 0.2
@onready var attack_buffer := 1
@onready var input_frozen := false

func _physics_process(_delta: float):
	var curr_frame : float = Time.get_unix_time_from_system()
	direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	if direction != Vector2.ZERO:
		prev_direction = direction
	
	if Input.is_action_just_pressed("cast") or Input.is_action_just_pressed("uncast"):
		attack_frame = Time.get_unix_time_from_system()
		attack_direction = prev_direction
	
	if direction and not input_frozen:
		velocity = direction * SPEED
	else:
		velocity = Vector2.ZERO
	
	move_and_slide()
	update_animation_parameters()
	
	input_frozen = !(curr_frame - attack_frame > attack_buffer)

func update_animation_parameters():
	var curr_frame : float = Time.get_unix_time_from_system()
	var is_attacking = (curr_frame - attack_frame) < attack_duration
	var is_buffered = (curr_frame - attack_frame) < attack_buffer and (curr_frame - attack_frame) > attack_duration
	
	animation_tree['parameters/conditions/is_attacking'] = is_attacking
	animation_tree['parameters/conditions/is_idle'] = not is_attacking and (is_buffered or (direction == Vector2.ZERO))
	
	animation_tree['parameters/conditions/is_moving'] = !(animation_tree['parameters/conditions/is_idle'])
	
	animation_tree['parameters/Idle/blend_position'] = prev_direction
	animation_tree['parameters/Walk/blend_position'] = prev_direction
	animation_tree['parameters/Attack/blend_position'] = attack_direction


func _on_star_handler_cast_spell(stars: Array[RigidBody2D]) -> void:
	$CPUParticles2D.emitting = true

func _on_cpu_particles_2d_finished() -> void:
	casted.emit()
