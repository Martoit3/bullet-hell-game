extends Node2D

@export var enemy_scene: PackedScene
@export var strong_enemy_scene: PackedScene
@export var spawn_distance: float = 250
@export var unlock_level: int = 5
@export var start_chance: float = 0.05
@export var chance_per_second: float = 0.005
@export var max_chance: float = 0.6
@export var min_wait_time: float = 0.2

@onready var enemy_spawn_timer: Timer = $Timers/EnemySpawnTimer

var player: Node2D
var time_unlocked := 0.0
var base_wait_time: float
var run_time := 0.0

func _ready() -> void:
	base_wait_time = enemy_spawn_timer.wait_time

func _process(delta: float) -> void:
	if player == null:
		player = get_tree().get_first_node_in_group("player")
		return
	run_time += delta
	if player.level >= unlock_level:
		time_unlocked += delta

func pick_enemy() -> PackedScene:
	if player.level < unlock_level or strong_enemy_scene == null:
		return enemy_scene
	var chance := minf(start_chance + time_unlocked * chance_per_second, max_chance)
	if randf() < chance:
		return strong_enemy_scene
	return enemy_scene

func _on_enemy_spawn_timer_timeout() -> void:
	if player == null or enemy_scene == null:
		return
	var enemy = pick_enemy().instantiate()
	enemy.health += int(run_time/60.0)
	var offset := Vector2.from_angle(randf() * TAU) * spawn_distance
	add_child(enemy)
	enemy.global_position = player.global_position + offset
	enemy.reset_physics_interpolation()
	enemy_spawn_timer.wait_time = maxf(base_wait_time - 0.0005 * player.score, min_wait_time)
