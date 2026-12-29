extends Node2D

@export var layer_count: int = 4
@export var stars_per_layer: int = 60
@export var tile_size := Vector2(640, 360)

var canvases: Array[Node2D] = []
var time := 0.0

@export var twinkle_amount := 0.6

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
		stars.draw.connect(draw_stars.bind(stars, make_stars(depth)))
		layer.add_child(stars)
		canvases.append(stars)


func _process(delta: float) -> void:
	time += delta
	for canvas in canvases:
		canvas.queue_redraw()

func make_stars(depth: float) -> Array:
	var max_size := lerpf(2.0, 0.75, depth)
	var list := []
	for n in stars_per_layer:
		var color := random_star_color()
		color.a = lerpf(0.9, 0.2, depth)
		list.append({
			"pos": Vector2(randf() * tile_size.x, randf() * tile_size.y),
			"size": randf_range(max_size * 0.4, max_size),
			"color": color,
			"phase": randf() * TAU,
			"speed": randf_range(1.0, 4.0),
		})
	return list
	
func random_star_color() -> Color:
	var t := randf_range(-1.0, 1.0)
	if t < 0.0:
		return Color.WHITE.lerp(Color("fff2a8"), -t)
	return Color.WHITE.lerp(Color("a8d4ff"), t)

func draw_stars(canvas: Node2D, list: Array) -> void:
	for star in list:
		var color: Color = star.color
		var wave := 0.5 + 0.5 * sin(time * star.speed + star.phase)
		color.a *= 1.0 - twinkle_amount * wave
		canvas.draw_rect(Rect2(star.pos, Vector2.ONE * star.size), color)
