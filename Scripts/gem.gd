extends Area2D

var player: CharacterBody2D = null
var pull_distance: float = 35



func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	add_to_group("gems")
	
func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player and global_position.distance_to(player.global_position) < pull_distance:
		global_position = global_position.move_toward(player.global_position, 150.0 * delta)
