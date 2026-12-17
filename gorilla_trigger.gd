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
		
		if dialogue_box == null:
			dialogue_box = get_tree().current_scene.get_node_or_null("CanvasLayer/DialogueBox")
		if dialogue_box == null:
			return
		
		var dialog_gorilla = [
			{
				"name": "Seli",
				"text": "A-Ali! Gorila itu dirasuki energi gelap! Kata Av, tahan hantamannya pakai Tameng Transparan (1) lalu balas serang!",
				"portrait": seli_portrait
			},
			{
				"name": "Ali",
				"text": "Tenang, Sel! Aku bakal hajar dia pakai Pukulan Berdentum (2) sampai energinya bersih lagi!",
				"portrait": ali_portrait
			}
		]
		dialogue_box.start_dialogue(dialog_gorilla)
