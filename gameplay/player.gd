extends CharacterBody2D

@onready var animation_tree: AnimationTree = $AnimationTree

const SPEED = 150.0

@onready var prev_direction : Vector2
@onready var direction : Vector2
@onready var attack_direction : Vector2

@onready var casting := false
@onready var attacking := false
@onready var input_frozen := false

func _physics_process(_delta: float):
	direction = Input.get_vector('move_left', 'move_right', 'move_up', 'move_down')
	
	if direction != Vector2.ZERO:
		prev_direction = direction
	
	if Input.is_action_just_pressed('cast'):
		attack_direction = prev_direction
		casting = true
	
	if Input.is_action_just_pressed('uncast'):
		casting = false
	
	if direction and not attacking and not casting:
		velocity = direction * SPEED
	else:
		velocity = Vector2.ZERO
	
	move_and_slide()
	update_animation_parameters()

func update_animation_parameters():
	animation_tree['parameters/conditions/is_casting'] = casting
	animation_tree['parameters/conditions/is_attacking'] = attacking
	
	animation_tree['parameters/conditions/is_idle'] = direction == Vector2.ZERO and not casting
	animation_tree['parameters/conditions/is_moving'] = direction != Vector2.ZERO and not casting
	
	animation_tree['parameters/Idle/blend_position'] = prev_direction
	animation_tree['parameters/Walk/blend_position'] = prev_direction
	animation_tree['parameters/Attack/blend_position'] = attack_direction

func _on_star_handler_cast_spell(stars: Array[RigidBody2D]) -> void:
	attacking = true
	casting = false

func _on_star_handler_finish_spell() -> void:
	attacking = false
