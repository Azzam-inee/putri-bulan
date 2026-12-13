extends Control

@onready var player = get_node("../../Player")
@onready var retry_button: Button = $RetryButton


func _ready():
	# Pastikan panel tersembunyi saat game baru mulai
	visible = false
	
	# Hubungkan sinyal health_changed dari Player
	player.health_changed.connect(_on_player_health_changed)
	
	# Hubungkan klik tombol TRY AGAIN
	retry_button.pressed.connect(_on_retry_button_pressed)


func _on_player_health_changed(current_health: int, _max_health: int):
	if current_health <= 0:
		visible = true


func _on_retry_button_pressed():
	# Mengulang scene yang sedang aktif dari awal
	get_tree().reload_current_scene()
