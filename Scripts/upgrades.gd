extends CanvasLayer

var upgrade_list := [
	{"id": "fire_rate", "name": "Fire Rate +15%", "limit": 6},
	{"id": "damage", "name": "Damage +1", "limit": 5},
	{"id": "multishot", "name": "Extra Bullet", "limit": 4},
	{"id": "pierce", "name": "Piercing Shots", "limit": 3},
	{"id": "speed", "name": "Move Speed +10%", "limit": 5},
	{"id": "range", "name": "Range +20%", "limit": 4},
	{"id": "magnet", "name": "Gem Magnet +40%", "limit": 4},
	{"id": "regen", "name": "Regen Health", "limit": 1}
]

var levels := {}    # how many times each was picked
var choices := []
var buttons: Array[Node] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	buttons = find_children("*", "Button")
	for i in buttons.size():
		buttons[i].pressed.connect(choose.bind(i))

func open() -> void:
	var available := upgrade_list.filter(func(u): return levels.get(u["id"], 0) < u["limit"])
	if available.is_empty():
		return
	available.shuffle()
	choices = available.slice(0, buttons.size())
	for i in buttons.size():
		buttons[i].visible = i < choices.size()
		if i < choices.size():
			buttons[i].text = choices[i]["name"]
	show()
	get_tree().paused = true

func choose(index: int) -> void:
	var id: String = choices[index]["id"]
	levels[id] = levels.get(id, 0) + 1
	apply(id)
	hide()
	get_tree().paused = false

func apply(id: String) -> void:
	var player = get_tree().get_first_node_in_group("player")
	match id:
		"fire_rate": player.get_node("ShootTimer").wait_time *= 0.85
		"damage": player.damage += 1
		"multishot": player.bullet_count += 1
		"pierce": player.pierce += 1
		"speed": player.max_speed *= 1.1
		"range": player.shoot_range *= 1.2
		"magnet": player.pickup_range *= 1.4
		"regen": player.regen = true
