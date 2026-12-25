extends RigidBody2D

const MAX_SPEED = 600
const MAX_TORQUE = 10000

@onready var RNG := RandomNumberGenerator.new()

@onready var masses : Array[float] = [0.5, 10, 100]
@onready var region_sizes : Array[Rect2] = [
	Rect2(Vector2(0, 0), Vector2(96, 96)),
	Rect2(Vector2(96, 0), Vector2(96, 96)),
	Rect2(Vector2(192, 0), Vector2(64, 96))
]
@onready var frame_info : Array[Vector2] = [
	Vector2(3, 3),
	Vector2(2, 2),
	Vector2(1, 1)
]

@onready var player_inside := false

@onready var index : int
@onready var speed : float
@onready var direction := Vector2(1, 0)

func _ready() -> void:
	RNG.randomize()
	index = RNG.rand_weighted([4, 1, 0.5])
	
	$Sprite2D.region_rect = region_sizes[index]
	$Sprite2D.hframes = frame_info[index].x
	$Sprite2D.vframes = frame_info[index].y
	
	$Area2D/CollisionShape2D.shape = RectangleShape2D.new()
	$Area2D/CollisionShape2D.shape.size = Vector2(
		2 * $Sprite2D.region_rect.size.x/$Sprite2D.hframes,
		2 * $Sprite2D.region_rect.size.y/$Sprite2D.vframes
	)
	
	$Sprite2D.frame = RNG.randi_range(0, ($Sprite2D.hframes * $Sprite2D.vframes) - 1)
	
	mass = masses[index]
	speed = RNG.randf_range(MAX_SPEED/3, MAX_SPEED)
	direction = direction.rotated(RNG.randf_range(0, 2 * PI))
	constant_torque = [-1, 1].pick_random() * RNG.randf_range(MAX_TORQUE/4, MAX_TORQUE)

func _physics_process(delta: float) -> void:
	linear_velocity = speed * direction
	
	if player_inside:
		modulate = Color('ffffff40')
	else:
		modulate = Color('ffffff')

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	$Timer.start()

func _on_timer_timeout() -> void:
	queue_free()

func _on_body_entered(body: Node) -> void:
	player_inside = true

func _on_body_exited(body: Node) -> void:
	player_inside = false
	modulate = Color('ffffff')
