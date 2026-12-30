extends CharacterBody2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var gem_bar: ProgressBar = $"../UI/UpgradeBar"
@onready var score_label: Label = $"../UI/ScoreLabel"
@onready var level_label: Label = $"../UI/Level"
@onready var base_scale: Vector2 = $Sprite2D.scale
@onready var upgrades = $"../Upgrade"

@export var max_speed: float = 75
@export var acceleration: float = 1200
@export var friction: float = 1500
@export var bullet_scene: PackedScene
@export var shoot_range: float = 150


var last_facing: Vector2 = Vector2.RIGHT
var gems := 0
var score := 0
var upgrade_cost: float = 10
var upgrade_amount: int = 0
var pitch := 0.0
var level := 1



func _ready() -> void:
	print("player ready")
	$ShootTimer.timeout.connect(shoot)
	$ShootTimer.start()
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	upgrades.upgrade_chosen.connect(apply_upgrade)
	
func _process(delta: float) -> void:
	if gem_bar.max_value != upgrade_cost:
		gem_bar.max_value = upgrade_cost
	try_upgrade()

func _physics_process(delta):
	var direction = Input.get_vector("left", "right", "up", "down")
	if direction != Vector2.ZERO:
		velocity = velocity.move_toward(direction * max_speed, acceleration * delta)
	else:
		velocity = velocity .move_toward(Vector2.ZERO, friction * delta)
	sprite.rotation = lerp_angle(sprite.rotation, velocity.x / max_speed * .25, 10 * delta)
	pitch = lerpf(pitch, clampf(-velocity.y / max_speed, -0.5, 0.5), 10.0 * delta)
	sprite.material.set_shader_parameter("pitch", pitch)
	sprite.scale = base_scale
	$Thruster.emitting = direction != Vector2.ZERO
	if direction != Vector2.ZERO:
		$Thruster.direction = -direction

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
	bullet.global_position = global_position
	get_parent().add_child(bullet)
	bullet.reset_physics_interpolation()

func add_gem() -> void:
	gem_bar.value += 1
	gems += 1
	score += 1
	score_label.text = "Score: " + str(score)
	print("Gems: ", gems, ": Score: ", score)

func try_upgrade() -> void:
	if gems >= upgrade_cost:
		upgrades.open()
		gem_bar.value = 0
		level += 1
		upgrade_amount += 1
		upgrade_cost += upgrade_amount
		gems = 0
		level_label.text = "Lv. " + str(level)
		
func apply_upgrade(index: int) -> void:
	match index:
		0:
			$ShootTimer.wait_time*= .85
			print("shoottimer")
		1:
			max_speed *= 1.1
			print("maxspeed")
			
		2:
			shoot_range *= 1.2
			print("shootrange")
