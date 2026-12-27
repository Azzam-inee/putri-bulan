extends Area2D

var has_played: bool = false

@export var ali_portrait: Texture2D
@export var seli_portrait: Texture2D

@onready var dialogue_box = $"../CanvasLayer/DialogueBox"


func _ready():
	body_entered.connect(_on_body_entered)


func _on_body_entered(body):
	if has_played:
		return
	
	if body.is_in_group("player") or body.name == "Player":
		has_played = true
		
		# Buka skill pertama Ali (Tameng Transparan) sebagai bekal awal
		if body.has_method("unlock_skill"):
			body.unlock_skill("TAMENG_TRANSPARAN")
		
		var dialog_ilios = [
			{
				"name": "Seli",
				"text": "Ali! Cahaya hijau di alun-alun Kota Ilios tadi... Raib benar-benar dibawa pergi oleh Tamus!",
				"portrait": seli_portrait
			},
			{
				"name": "Ali",
				"text": "Tenang, Seli. Jejak portalnya mengarah keluar gerbang kota menuju Peternakan Lebah.",
				"portrait": ali_portrait
			},
			{
				"name": "Seli",
				"text": "Hati-hati, Ali! Kawanan lebah di peternakan luar kota terlihat agresif terkena energi gelap.",
				"portrait": seli_portrait
			},
			{
				"name": "Ali",
				"text": "Aku sudah menyiapkan Tameng Transparan (Tombol 1). Ayo kita kejar dan selamatkan Raib!",
				"portrait": ali_portrait
			}
		]
		
		dialogue_box.start_dialogue(dialog_ilios)
		$"../SeliNPC".follow_enabled = true
