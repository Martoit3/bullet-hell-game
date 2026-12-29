extends Label

var time_elapsed: float = 0.0
var is_running: bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not is_running:
		return
	time_elapsed += delta
	update_label_text()
	
func update_label_text() -> void:
	var minutes: int = int(time_elapsed) / 60
	var seconds: int = int(time_elapsed) % 60
	text = "%02d:%02d" % [minutes, seconds]
