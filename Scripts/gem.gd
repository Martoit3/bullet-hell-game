extends Area2D

var player: CharacterBody2D = null
var pull_distance: float = 35



func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	add_to_group("gems")
	
func _physics_process(delta: float) -> void:
	if player and global_position.distance_to(player.global_position) < pull_distance:
		global_position = global_position.move_toward(player.global_position, 150.0 * delta)
		
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.add_gem()
		queue_free()
