extends Area2D

@export var ali_portrait: Texture2D
@export var seli_portrait: Texture2D

var has_played: bool = false
@onready var dialogue_box = get_node_or_null("../CanvasLayer/DialogueBox")


func _ready():
	body_entered.connect(_on_body_entered)


func _on_body_entered(body):
	if has_played:
		return
	if body.is_in_group("player") or body.name == "Player":
		has_played = true
		
		# Buka skill Pukulan Berdentum di Area Lebah
		if body.has_method("unlock_skill"):
			body.unlock_skill("pukulan_berdentum")
		
		if dialogue_box == null:
			dialogue_box = get_tree().current_scene.get_node_or_null("CanvasLayer/DialogueBox")
		if dialogue_box == null:
			return
		
		var dialog_lebah = [
			{
				"name": "Seli",
				"text": "Gawat, kawanan lebahnya mulai menyerang! Kata Av, pakai Tameng Transparan (1) untuk bertahan!",
				"portrait": seli_portrait
			},
			{
				"name": "Ali",
				"text": "Saatnya pakai Pukulan Berdentum (Tombol 2) untuk menghalau mereka!",
				"portrait": ali_portrait
			}
		]
		dialogue_box.start_dialogue(dialog_lebah)
