extends CanvasLayer

signal upgrade_chosen(index: int)



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide()
	var buttons := find_children("*", "Button")
	for i in buttons.size():
		buttons[i].pressed.connect(choose.bind(i))


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func open() -> void:
	show()
	get_tree().paused = true

func choose(index: int) -> void:
	hide()
	get_tree().paused = false
	upgrade_chosen.emit(index)
