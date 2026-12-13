
extends HBoxContainer

@onready var player = get_node("../../Player")


func _ready():

	player.health_changed.connect(_on_health_changed)

	_on_health_changed(
		player.current_health,
		player.max_health
	)


func _on_health_changed(current_health, _max_health):

	var hearts = get_children()

	var filled_hearts = int(ceil(float(current_health) / 20.0))

	for i in range(hearts.size()):

		if i < filled_hearts:
			hearts[i].text = "♥"
		else:
			hearts[i].text = "♡"
