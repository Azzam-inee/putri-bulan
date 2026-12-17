extends Area2D

@export_file("*.tscn") var next_scene_path: String = ""
@export var require_boss_defeated: bool = false

var is_locked: bool = false
var is_changing: bool = false


func _ready():
	is_locked = require_boss_defeated
	body_entered.connect(_on_body_entered)


func unlock_portal():
	is_locked = false
	print("Gerbang menuju area berikutnya terbuka!")


func _on_body_entered(body):
	if is_changing or is_locked:
		return
	
	if body.is_in_group("player") or body.name == "Player":
		if next_scene_path == "":
			push_warning("Next Scene Path belum diisi di Inspector PortalLevel!")
			return
		
		is_changing = true
		call_deferred("_go_to_next_scene")


func _go_to_next_scene():
	get_tree().change_scene_to_file(next_scene_path)
