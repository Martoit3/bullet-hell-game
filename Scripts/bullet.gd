extends Area2D

@export var speed: float = 200

var direction := Vector2.RIGHT
var damage := 1
var pierce = 0

func _ready() -> void:
	
	body_entered.connect(_on_body_entered)
	get_tree().create_timer(3.0, false).timeout.connect(queue_free)
	
func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if is_queued_for_deletion(): 
		return
	if body.is_in_group("enemies"):
		body.take_damage(damage)
		if pierce > 0:
			pierce -= 1
		else:
			queue_free()
		
func _draw() -> void:
	draw_circle(Vector2.ZERO, 3.0, Color.CYAN)
	draw_circle(Vector2.ZERO, 1.5, Color.WHITE)  # bright center
