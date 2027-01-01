extends CharacterBody2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var gem_bar: ProgressBar = $"../UI/UpgradeBar"
@onready var score_label: Label = $"../UI/ScoreLabel"
@onready var level_label: Label = $"../UI/Level"
@onready var base_scale: Vector2 = $Sprite2D.scale
@onready var upgrades = $"../Upgrade"
@onready var health_bar: ProgressBar = $"../UI/HealthBar"
@onready var hurtbox: Area2D = $Hurtbox

@export var max_speed: float = 75
@export var acceleration: float = 1200
@export var friction: float = 1500
@export var bullet_scene: PackedScene
@export var explosion_scene: PackedScene
@export var shoot_range: float = 50
@export var max_health: int = 5
@export var invincible_time: float = 1.0
@export var regen_time: float = 5.0


var last_facing: Vector2 = Vector2.RIGHT
var gems := 0
var score := 0
var upgrade_cost: float = 10
var upgrade_amount: int = 0
var pitch := 0.0
var level := 1
var damage := 1
var bullet_count := 1
var pierce := 0
var pickup_range := 35.0
var health: float
var invincible := 0.0
var regen: bool = false
var regen_timer := 0.0



func _ready() -> void:
	print("player ready")
	$ShootTimer.timeout.connect(shoot)
	$ShootTimer.start()
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	health = max_health
	health_bar.max_value = max_health
	health_bar.value = health
	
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
	if regen and health < max_health:
		regen_timer += delta
		if regen_timer >= regen_time:
			regen_timer = 0.0
			health = minf(health + .5, max_health)
			health_bar.value = health

	move_and_slide()
	check_damage(delta)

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
	var aim := global_position.direction_to(target.global_position)
	for i in bullet_count:
		var angle := deg_to_rad(12) * (i - (bullet_count - 1) / 2.0)
		var bullet = bullet_scene.instantiate()
		bullet.direction = aim.rotated(angle)
		bullet.damage = damage
		bullet.pierce = pierce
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
		
func check_damage(delta: float) -> void:
	if invincible > 0.0:
		invincible -= delta
		sprite.visible = invincible <= 0.0 or int(invincible * 10) % 2 == 0
		return
	for body in hurtbox.get_overlapping_bodies():
		if body.is_in_group("enemies"):
			take_damage(body.damage)
			return
				
func take_damage(amount: int) -> void:
	health -= amount
	health_bar.value = health
	invincible = invincible_time
	if health <= 0:
		die()

func die() -> void:
	var boom = explosion_scene.instantiate()
	boom.position = position
	boom.scale = Vector2(2,2)
	get_parent().add_child(boom)
	sprite.visible = false
	$Thruster.emitting = false
	$ShootTimer.stop()
	set_process(false)
	set_physics_process(false)
	await get_tree().create_timer(1.0).timeout
	get_tree().reload_current_scene()
