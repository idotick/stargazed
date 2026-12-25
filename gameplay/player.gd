extends CharacterBody2D

signal hp_changed(new_hp: int)
signal killed

@onready var animation_tree: AnimationTree = $AnimationTree

const SPEED = 150.0

@onready var prev_direction : Vector2
@onready var direction : Vector2
@onready var attack_direction : Vector2

@onready var health : int = 100:
	set(value):
		health = clampi(value, 0, 100)
		hp_changed.emit(health)
	get():
		return health

@onready var casting := false
@onready var attacking := false
@onready var hurting := false
@onready var dead := false
@onready var input_frozen := false

func _physics_process(_delta: float):
	if input_frozen:
		velocity = Vector2.ZERO
		return
	
	direction = Input.get_vector('move_left', 'move_right', 'move_up', 'move_down')
	
	if direction != Vector2.ZERO:
		prev_direction = direction
	
	if Input.is_action_just_pressed('cast'):
		attack_direction = prev_direction
		casting = true
	
	if Input.is_action_just_pressed('uncast'):
		casting = false
	
	if direction and not attacking:
		velocity = direction * SPEED
	else:
		velocity = Vector2.ZERO
	
	move_and_slide()
	update_animation_parameters()

func update_animation_parameters():
	animation_tree.set('parameters/conditions/is_casting', casting)
	animation_tree.set('parameters/conditions/is_attacking', attacking)
	
	animation_tree.set('parameters/conditions/is_idle', direction == Vector2.ZERO and not casting)
	animation_tree.set('parameters/conditions/is_moving', direction != Vector2.ZERO and not casting)
	
	animation_tree.set('parameters/conditions/is_hurt', hurting)
	animation_tree.set('parameters/conditions/is_dying', dead)
	
	animation_tree.set('parameters/Hurt/blend_position', prev_direction)
	animation_tree.set('parameters/Idle/blend_position', prev_direction)
	animation_tree.set('parameters/Walk/blend_position', prev_direction)
	animation_tree.set('parameters/Attack/blend_position', attack_direction)

func _on_star_handler_cast_spell(stars: Array[RigidBody2D]) -> void:
	attacking = true
	casting = false

func _on_star_handler_finish_spell() -> void:
	attacking = false

func _on_hurtbox_body_entered(body: Node2D) -> void:
	hurting = true
	health -= body.damage

func _on_hp_changed(hp: int) -> void:
	if health <= 0:
		dead = true
		killed.emit()

func _on_animation_tree_animation_finished(anim_name: StringName) -> void:
	if anim_name.begins_with('hurt'):
		hurting = false
	
	if anim_name.begins_with('die'):
		input_frozen = true
