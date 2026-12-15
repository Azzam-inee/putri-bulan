extends CanvasLayer

@export_file("*.tscn") var next_scene_path: String = ""
@export var anim_name: String = "play_cutscene"
@export var bisa_di_skip: bool = true

# Tata letak template cast: viewport 1152x648 (lihat project.godot), DialogueBox 140px.
const TENGAH_LAYAR := Vector2(576, 324)
const DASAR_KARAKTER := 500.0
const SKALA_KARAKTER := 2.0
const LEBAR_SLOT := 210.0
const SKALA_PORTAL := 3.0
const SKALA_AURA := 6.0

const PETA_MATAHARI := "res://Assets/Cutscenes/prolog/adegan_2_peta_matahari.png"

# Hasil audit aset: awalan nama file per pose. Pose tanpa file akan discan di folder.
const KARAKTER := {
	"ali": {"folder": "res://Assets/Characters/player", "idle": "idle", "walk": "walk", "run": "run", "combat": "push", "hurt": "hurt"},
	"ilo": {"folder": "res://Assets/Characters/ilo", "idle": "idle", "walk": "walk", "combat": "push", "hurt": "hurt"},
	"raib": {"folder": "res://Assets/Characters/raib", "idle": "idle", "walk": "walk", "run": "run", "combat": "push", "hurt": "hurt"},
	"seli": {"folder": "res://Assets/Characters/seli", "idle": "idle", "walk": "walk", "run": "run", "combat": "push", "hurt": "hurt"},
	"tamus": {"folder": "res://Assets/Characters/tamus", "idle": "idle", "walk": "walk", "run": "run", "combat": "cast", "hurt": "hurt"},
}
const EFEK := {
	"portal": "res://Assets/Effect/skills/tamus_portal/loop_0.png",
	"aura": "res://Assets/Effect/skills/tamus_energi_hijau/bola_loop_0.png",
	"ikat": "res://Assets/Effect/skills/tamus_energi_hijau/ikatan_0.png",
	"matahari": "res://Assets/Effect/skills/resonansi_matahari/kumpul_5.png",
}

@onready var slide_image: TextureRect = $SlideImage
@onready var cast_template: Control = $CastTemplate
@onready var portal_effect: TextureRect = $CastTemplate/PortalEffect
@onready var aura_effect: TextureRect = $CastTemplate/AuraEffect
@onready var bind_effect: TextureRect = $CastTemplate/BindEffect
@onready var flash_overlay: ColorRect = $FlashOverlay
@onready var inset_image: TextureRect = $InsetImage
@onready var narrative_text: RichTextLabel = $DialogueBox/MarginContainer/VBoxContainer/NarrativeText
@onready var karakter := {
	"ilo": $CastTemplate/CharIlo,
	"ali": $CastTemplate/CharAli,
	"raib": $CastTemplate/CharRaib,
	"seli": $CastTemplate/CharSeli,
	"tamus": $CastTemplate/CharTamus,
}

var _tween_teks: Tween
var _tween_adegan: Tween
var _selesai := false


func _ready() -> void:
	slide_image.pivot_offset = slide_image.size * 0.5
	inset_image.texture = load(PETA_MATAHARI if ResourceLoader.exists(PETA_MATAHARI) else EFEK["matahari"])
	inset_image.modulate.a = 0.0
	cast_template.visible = true
	set_slide("", ["ali", "raib", "seli"], false, "idle")

	var player := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if player == null:
		return
	player.animation_finished.connect(_on_animasi_selesai)
	if anim_name != "" and player.has_animation(anim_name):
		player.play(anim_name)


# Dipanggil lewat Call Method Track AnimationPlayer (argumen track selalu Array tanpa tipe).
func slide_track(image_path: String, chars: Array = [], show_portal: bool = false, pose: String = "idle") -> void:
	var daftar: Array[String] = []
	for nama in chars:
		daftar.append(String(nama))
	set_slide(image_path, daftar, show_portal, pose)


func set_slide(image_path: String, fallback_chars: Array[String] = [], show_portal: bool = false, pose: String = "idle") -> void:
	_reset_efek()

	if ResourceLoader.exists(image_path):
		slide_image.texture = load(image_path)
		slide_image.visible = true
		cast_template.visible = false
		return

	slide_image.visible = false
	cast_template.visible = true
	_susun_cast(fallback_chars, show_portal, pose)


func tampilkan_teks(teks: String, durasi_ketik: float = 1.8) -> void:
	if _tween_teks:
		_tween_teks.kill()
	narrative_text.text = teks
	narrative_text.visible_ratio = 0.0
	if teks == "":
		return
	_tween_teks = create_tween()
	_tween_teks.tween_property(narrative_text, "visible_ratio", 1.0, durasi_ketik)


func _susun_cast(daftar: Array[String], show_portal: bool, pose: String) -> void:
	var tampil: Array[TextureRect] = []
	for nama in daftar:
		var node: TextureRect = karakter.get(nama)
		var path := _path_karakter(nama, pose)
		if node == null or path == "":
			print("Cutscene: sprite '%s' (pose %s) tidak ditemukan" % [nama, pose])
			continue
		node.texture = load(path)
		node.size = node.texture.get_size() * SKALA_KARAKTER
		node.visible = true
		tampil.append(node)

	for node in karakter.values():
		if not tampil.has(node):
			node.visible = false

	var jumlah := tampil.size()
	for i in jumlah:
		var node := tampil[i]
		node.position = Vector2(
			TENGAH_LAYAR.x + (i - (jumlah - 1) * 0.5) * LEBAR_SLOT - node.size.x * 0.5,
			DASAR_KARAKTER - node.size.y
		)

	portal_effect.visible = show_portal
	aura_effect.visible = show_portal and tampil.has(karakter["tamus"])
	if not show_portal or jumlah == 0:
		return

	# Portal menempel pada Tamus; tanpa Tamus, portal berada satu slot di kanan barisan.
	var pusat := tampil[jumlah - 1].position + tampil[jumlah - 1].size * 0.5
	if not tampil.has(karakter["tamus"]):
		pusat.x += LEBAR_SLOT * 0.9
	portal_effect.texture = load(EFEK["portal"])
	portal_effect.size = portal_effect.texture.get_size() * SKALA_PORTAL
	portal_effect.position = pusat - portal_effect.size * 0.5 + Vector2(0, 20)
	aura_effect.texture = load(EFEK["aura"])
	aura_effect.size = aura_effect.texture.get_size() * SKALA_AURA
	aura_effect.position = pusat - aura_effect.size * 0.5


# Mengembalikan semua efek adegan ke kondisi default sebelum adegan baru.
func _reset_efek() -> void:
	_hapus_tween_adegan()
	for node in karakter.values():
		node.scale = Vector2.ONE
		node.modulate = Color.WHITE
	for node in [bind_effect, portal_effect]:
		node.scale = Vector2.ONE
		node.modulate = Color.WHITE
	aura_effect.scale = Vector2.ONE
	aura_effect.modulate = Color(1, 1, 1, 0.6)  # sama dengan default AuraEffect di scene
	bind_effect.visible = false
	flash_overlay.color.a = 0.0


# ==========================================
# EFEK ADEGAN KONFLIK (hanya saat CastTemplate dipakai)
# ==========================================
func ikat_raib_energi_hijau(aktif: bool) -> void:
	if not cast_template.visible:
		return
	var raib: TextureRect = karakter["raib"]
	_ganti_pose(raib, "raib", "hurt" if aktif else "idle")
	raib.modulate = Color(0.72, 1.0, 0.82) if aktif else Color.WHITE
	bind_effect.visible = aktif
	if aktif:
		bind_effect.texture = load(EFEK["ikat"])
		bind_effect.position = raib.position
		bind_effect.size = raib.size


func tarik_raib_ke_portal(durasi_tarik: float = 0.6, durasi_masuk: float = 0.8) -> void:
	if not cast_template.visible:
		return
	var raib: TextureRect = karakter["raib"]
	var tamus: TextureRect = karakter["tamus"]
	if not raib.visible:
		return

	var acuan := portal_effect.position + portal_effect.size * 0.5
	if tamus.visible:
		acuan = tamus.position + tamus.size * 0.5 + Vector2(raib.size.x * 0.2, 0)
	var tujuan := acuan - raib.size * 0.5

	_hapus_tween_adegan()
	_tween_adegan = create_tween()
	_tween_adegan.tween_property(raib, "position", tujuan, durasi_tarik)
	_tween_adegan.parallel().tween_property(bind_effect, "position", tujuan, durasi_tarik)

	var mulai := true
	for node in [raib, bind_effect, tamus, aura_effect]:
		_siap_pivot(node)
		if mulai:
			_tween_adegan.tween_property(node, "scale", Vector2.ZERO, durasi_masuk)
			mulai = false
		else:
			_tween_adegan.parallel().tween_property(node, "scale", Vector2.ZERO, durasi_masuk)
		_tween_adegan.parallel().tween_property(node, "modulate:a", 0.0, durasi_masuk)


func kejar_dan_tutup_portal(durasi_kejar: float = 0.9, durasi_tutup: float = 0.4) -> void:
	if not cast_template.visible:
		return
	var pusat := portal_effect.position + portal_effect.size * 0.5

	_hapus_tween_adegan()
	_tween_adegan = create_tween()
	var mulai := true
	for nama in ["ali", "seli"]:
		var node: TextureRect = karakter[nama]
		if not node.visible:
			continue
		_ganti_pose(node, nama, "run")
		var arah := signf(pusat.x - (node.position.x + node.size.x * 0.5))
		var tujuan := node.position.x + arah * 130.0
		if mulai:
			_tween_adegan.tween_property(node, "position:x", tujuan, durasi_kejar)
			mulai = false
		else:
			_tween_adegan.parallel().tween_property(node, "position:x", tujuan, durasi_kejar)

	_siap_pivot(portal_effect)
	_tween_adegan.tween_callback(_nyalakan_flash)
	_tween_adegan.tween_property(portal_effect, "scale", Vector2.ZERO, durasi_tutup)
	_tween_adegan.parallel().tween_property(flash_overlay, "color:a", 0.0, durasi_tutup)


func _nyalakan_flash() -> void:
	flash_overlay.color.a = 220.0 / 255.0


func _ganti_pose(node: TextureRect, nama: String, pose: String) -> void:
	var path := _path_karakter(nama, pose)
	if node != null and path != "":
		node.texture = load(path)


func _siap_pivot(node: TextureRect) -> void:
	node.pivot_offset = node.size * 0.5


func _hapus_tween_adegan() -> void:
	if _tween_adegan:
		_tween_adegan.kill()
		_tween_adegan = null


func _path_karakter(nama: String, pose: String) -> String:
	if not KARAKTER.has(nama):
		return ""
	var data: Dictionary = KARAKTER[nama]
	var folder: String = data["folder"]
	var prefix: String = data.get(pose, data["idle"])
	var frame := 2 if prefix in ["walk", "run"] else 0

	var path := "%s/%s_%d.png" % [folder, prefix, frame]
	if ResourceLoader.exists(path):
		return path
	# Cadangan: scan folder, cari awalan pose mana pun yang tersedia.
	return _scan_folder(folder, [prefix, String(data["idle"])])


# shortcut: hanya membaca daftar file res://, bukan arsip .pck di build export.
func _scan_folder(folder: String, prefixes: Array) -> String:
	var files := DirAccess.get_files_at(folder)
	files.sort()
	for prefix in prefixes:
		for file in files:
			if file.begins_with(prefix) and file.ends_with(".png"):
				return folder.path_join(file)
	return ""


func _unhandled_input(event: InputEvent) -> void:
	if not bisa_di_skip:
		return
	var klik: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if not (event.is_action_pressed("ui_accept") or klik):
		return

	get_viewport().set_input_as_handled()
	_lanjut()


func _on_animasi_selesai(_nama: StringName) -> void:
	# Animasi habis = lanjut, apa pun status efek ketik teks saat itu.
	if _tween_teks:
		_tween_teks.kill()
		narrative_text.visible_ratio = 1.0
	_lanjut()


func _lanjut() -> void:
	if _selesai:
		return
	# Tekan pertama: selesaikan efek ketik. Tekan kedua: pindah scene.
	if _tween_teks and _tween_teks.is_running():
		_tween_teks.kill()
		narrative_text.visible_ratio = 1.0
		return
	if next_scene_path.is_empty() or not ResourceLoader.exists(next_scene_path):
		return
	_selesai = true
	get_tree().call_deferred("change_scene_to_file", next_scene_path)
