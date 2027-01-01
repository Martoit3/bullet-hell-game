extends CharacterBody2D

@export var max_speed: float = 45.0 
@export var acceleration: float = 600.0
@export var friction: float = 800.0
@export var stopping_distance: float = 16.0
@export var separation_force: float = 1000.0
@export var separation_radius: float = 40.0
@export var gem_scene: PackedScene
@export var health: int = 1
@export var damage: int = 1
@export var explosion_scene: PackedScene

@onready var sprite: Sprite2D = $Sprite2D
@onready var separation_area: Area2D = $SeperationArea
var player: CharacterBody2D = null

func _ready() -> void:
	add_to_group("enemies")
	motion_mode = MOTION_MODE_FLOATING
	player = get_tree().get_first_node_in_group("player")
	sprite.scale *= randf_range(0.75, 1)
	var shade := randf_range(0.9, 1.0)
	sprite.self_modulate = Color(shade, shade, 1.0)

func _physics_process(delta: float) -> void:
	var target_velocity := Vector2.ZERO
	
	if player:
		var distance := global_position.distance_to(player.global_position)
		if distance > stopping_distance:
			var direction := global_position.direction_to(player.global_position)
			target_velocity = direction * max_speed
			
			if direction.x != 0:
				sprite.flip_h = direction.x < 0

	var push_vector := Vector2.ZERO
	for area in separation_area.get_overlapping_areas():
		var neighbor := area.get_parent() as Node2D
		if neighbor == self or not neighbor.is_in_group("enemies"):
			continue
		var diff: Vector2 = global_position - neighbor.global_position
		var dist := diff.length()
		# if they're stacked exactly, pick a random direction
		var away: Vector2 = diff / dist if dist > 0.1 else Vector2.from_angle(randf() * TAU)
		# 0 at the edge of the radius, 1 when fully overlapping
		var strength := clampf(1.0 - dist / separation_radius, 0.0, 1.0)
		push_vector += away * strength

	target_velocity += push_vector.limit_length(1.0) * separation_force

	if target_velocity != Vector2.ZERO:
		velocity = velocity.move_toward(target_velocity, acceleration * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		
	move_and_slide()

func die() -> void:
	var gem = gem_scene.instantiate()
	gem.position = $".".position
	get_parent().call_deferred("add_child", gem)
	var boom = explosion_scene.instantiate()
	boom.position = position
	boom.scale = Vector2(0.5, 0.5)
	boom.amount = 20
	get_parent().call_deferred("add_child", boom)
	queue_free()

func take_damage(amount: int) -> void:
	health -= amount
	modulate = Color(3, 3, 3)
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.15)
	if health <= 0: 
		die()
