extends Node2D

@export var enemy_scene: PackedScene
@export var spawn_distance: float = 250

@onready var enemy_spawn_timer: Timer = $Timers/EnemySpawnTimer



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass



func _on_enemy_spawn_timer_timeout() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null or enemy_scene == null:
		return
	var enemy = enemy_scene.instantiate()
	var offset := Vector2.from_angle(randf() * TAU) * spawn_distance
	add_child(enemy)
	enemy.global_position = player.global_position + offset
	enemy.reset_physics_interpolation()
