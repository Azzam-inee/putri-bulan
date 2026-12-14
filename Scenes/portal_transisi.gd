extends Area2D

@export_file("*.tscn") var cutscene_transisi_path: String = "res://Scenes/Cutscenes/transisi_map.tscn"

var _terpakai := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


# Player dikenali lewat group "player" (lihat player.tscn).
func _on_body_entered(body: Node2D) -> void:
	if _terpakai or not body.is_in_group("player"):
		return
	if cutscene_transisi_path.is_empty() or not ResourceLoader.exists(cutscene_transisi_path):
		return
	_terpakai = true
	get_tree().call_deferred("change_scene_to_file", cutscene_transisi_path)
