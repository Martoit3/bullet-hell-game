extends Area2D

@onready var sprite: Sprite2D = $Sprite2D

var player: CharacterBody2D = null
var pull_distance: float = 35
var bob_time := randf() * TAU



func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	add_to_group("gems")
	
func _physics_process(delta: float) -> void:
	if player and global_position.distance_to(player.global_position) < pull_distance:
		global_position = global_position.move_toward(player.global_position, 150.0 * delta)
	bob_time += delta * 4
	sprite.position.y = sin(bob_time) * 1.5
		
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.add_gem()
		queue_free()
