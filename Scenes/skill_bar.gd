extends HBoxContainer

@onready var player = get_node("../../Player")

# Pemetaan nama skill ke masing-masing node TextureRect
@onready var skill_icons = {
	"tameng_transparan": $IconTameng,
	"pukulan_berdentum": $IconPukulan,
	"teknik_kinetik": $IconKinetik,
	"petir_biru": $IconPetir,
	"resonansi_matahari": $IconResonansi
}


func _ready():
	# Awalnya redupkan semua ikon karena skill masih terkunci
	for skill_name in skill_icons.keys():
		var icon: TextureRect = skill_icons[skill_name]
		if player.unlocked_skills.get(skill_name, false):
			icon.modulate = Color(1, 1, 1, 1) # Terang penuh
		else:
			icon.modulate = Color(0.3, 0.3, 0.3, 0.6) # Gelap & semi-transparan

	# Dengarkan sinyal saat Ali membuka skill baru
	player.skill_unlocked.connect(_on_skill_unlocked)


func _on_skill_unlocked(skill_name: String):
	if skill_icons.has(skill_name):
		var icon: TextureRect = skill_icons[skill_name]
		# Animasi singkat membesar lalu menyala terang
		var tween = create_tween()
		tween.tween_property(icon, "scale", Vector2(1.25, 1.25), 0.15)
		tween.tween_property(icon, "scale", Vector2(1.0, 1.0), 0.15)
		icon.modulate = Color(1, 1, 1, 1)
