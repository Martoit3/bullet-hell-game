extends CharacterBody2D

@onready var sprite: Sprite2D = $Sprite2D

@export var max_speed: float = 75
@export var acceleration: float = 1200
@export var friction: float = 1500
@export var bullet_scene: PackedScene
@export var shoot_range: float = 150

var last_facing: Vector2 = Vector2.RIGHT



func _ready() -> void:
	print("player ready")
	$ShootTimer.timeout.connect(shoot)
	$ShootTimer.start()
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING

func _physics_process(delta):
	var direction = Input.get_vector("left", "right", "up", "down")
	if direction != Vector2.ZERO:
		velocity = velocity.move_toward(direction * max_speed, acceleration * delta)
		if direction.x != 0:
			sprite.flip_h = direction.x < 0
	else:
		velocity = velocity .move_toward(Vector2.ZERO, friction * delta)

	move_and_slide()

func find_nearest_enemy() -> Node2D:
	var nearest: Node2D = null
	var best := shoot_range
	for enemy: Node2D in get_tree().get_nodes_in_group("enemies"):
		var distance := global_position.distance_to(enemy.global_position)
		if distance < best:
			best = distance
			nearest = enemy
	return nearest

func shoot() -> void:
	var target := find_nearest_enemy()
	if target == null or bullet_scene == null:
		return
	var bullet = bullet_scene.instantiate()
	bullet.direction = global_position.direction_to(target.global_position)
	get_parent().add_child(bullet)
	bullet.global_position = global_position
