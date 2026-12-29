extends Node2D

@export var layer_count: int = 4
@export var stars_per_layer: int = 60
@export var tile_size := Vector2(640, 360)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	z_index = -10
	for i in range(layer_count -1, -1, -1):
		var depth := float(i) / maxi(layer_count - 1, 1)
		var layer := Parallax2D.new()
		layer.scroll_scale = Vector2.ONE * lerpf(0.6, 0.1, depth)
		layer.repeat_size = tile_size
		layer.repeat_times = 3
		add_child(layer)
		
		var stars:= Node2D.new()
		stars.draw.connect(draw_stars.bind(stars, depth))
		layer.add_child(stars)
		


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func draw_stars(canvas: Node2D, depth: float) -> void:
	var max_size = lerpf(2.0, .75, depth)
	var color := Color(1, 1, 1, lerpf(0.9, 0.2, depth))
	for n in stars_per_layer:
		var pos := Vector2(randf() * tile_size.x, randf() * tile_size.y)
		var star_size := randf_range(max_size * 0.4, max_size)
		canvas.draw_rect(Rect2(pos, Vector2.ONE * star_size), color)
