extends CanvasLayer

signal dialog_dikonfirmasi

@export_file("*.tscn") var next_scene_path: String = ""
@export_file("*.png", "*.jpg", "*.jpeg") var background_path: String = ""
@export var anim_name: String = "play_cutscene"
@export var bisa_di_skip: bool = true
# Matikan untuk mengatur posisi & flip_h karakter sendiri lewat drag di editor 2D.
@export var susun_otomatis: bool = true

# Preferensi pemutar bertahan antar scene cutscene selama sesi berjalan.
static var _pref_manual: bool = false
static var _pref_kecepatan: int = 0
const KECEPATAN_PILIHAN := [1.0, 1.5, 2.0]
const LABEL_KECEPATAN := ["1x", "1.5x", "2x"]
const KECEPATAN_TAHAN := 3.0

# Tata letak template cast: viewport 1152x648 (lihat project.godot), DialogueBox 140px.
const TENGAH_LAYAR := Vector2(576, 324)
const DASAR_KARAKTER := 500.0
const SKALA_KARAKTER := 1.0  # sama dengan sprite 1:1 di map lebah
const LEBAR_SLOT := 78.0
# Formasi ruang tamu Ilo (prolog adegan 1-2): Ilo duduk di sofa, tiga lainnya berdiri menghadapnya.
const DAFTAR_RUANG_TAMU := ["ilo", "ali", "raib", "seli"]
const POSISI_RUANG_TAMU := {
	"ilo": Vector2(151, 359),
	"ali": Vector2(283, 386),
	"raib": Vector2(334, 361),
	"seli": Vector2(399, 382),
}
# Formasi teras konfrontasi Tamus (prolog adegan 3 & konflik_penculikan): kelompok di kiri, Tamus di depan portal kanan.
const POSISI_TERAS_TAMUS := {
	"ali": Vector2(228, 389),
	"seli": Vector2(298, 384),
	"raib": Vector2(368, 376),
	"tamus": Vector2(742, 364),  # logis (790, 442): maju dari portal, dipakai juga di tahap berikutnya
}
# Bukaan teras: kiri-atas di dalam pintu lengkung; logis Ali (130,452), Seli (205,458), Raib (280,448).
const POSISI_MASUK_TERAS := {
	"ali": Vector2(88, 389),
	"seli": Vector2(158, 384),
	"raib": Vector2(228, 376),
}
const POSISI_TAMUS_AWAL_KELUAR := Vector2(777, 364)  # logis (825, 442)
const DAFTAR_KEJAR := ["ali", "seli"]
# Satu acuan portal untuk semua tahap cutscene teras; pusat sprite = PORTAL_POS.
const PORTAL_POS := Vector2(820, 435)
const SKALA_PORTAL := 1.5
const SKALA_PORTAL_TERAS := 1.25  # 120x160, ujung bawah ±507 tetap di atas DialogueBox (Y=508)
# Posisi kiri-atas saat lari: pusat visual Seli (820,445), Ali (745,448).
const POSISI_LARI_SELI := Vector2(774, 383)
const POSISI_LARI_ALI := Vector2(703, 399)
# Ruang tamu Ilo -> teras: Ali/Raib/Seli berjalan keluar kanan setelah percakapan selesai.
const TUJUAN_KELUAR_RUANG_TAMU := {
	"seli": Vector2(1220, 455),
	"raib": Vector2(1220, 445),
	"ali": Vector2(1220, 460),
}
const DURASI_KELUAR_RUANG_TAMU := {"seli": 2.6, "raib": 2.8, "ali": 3.0}
const DURASI_FADE_KELUAR := 0.5
const SKALA_AURA := 3.0
const SKALA_PENJAGA_PERPUS := 0.06
# Bubble percakapan: ukuran tetap 400x110, close-up memperbesar sprite 1.35x.
const LEBAR_BUBBLE := 400.0
const TINGGI_BUBBLE := 110.0
const SKALA_CLOSEUP := 1.35
# Kecepatan baca yang dipakai bersama oleh narasi dan bubble percakapan.
const DETIK_PER_KARAKTER := 0.012
const DURASI_KETIK_MIN := 0.3
const COOLDOWN_INPUT := 0.15
# Adegan 6 (garasi kapsul Ilo): PNG kapsul 2048x2048, skala 0.20 -> bodi ±350x170 px.
const SKALA_KAPSUL := 0.20  # PNG 2048 -> 409.6 px sebelum skala node
const SKALA_KAPSUL_KECIL := 0.6  # 40% lebih kecil dari ukuran sebelumnya
const FOLDER_KAPSUL := "res://Assets/Effect/skills/capsule/"
const KAPSUL_PARKIR := Vector2(760, 425)  # pusat visual kapsul saat terparkir
const KAPSUL_HOVER := Vector2(760, 400)
const KAPSUL_TERBANG := Vector2(1260, 180)
const KAPSUL_PINTU := Vector2(760, 430)
const DAFTAR_KAPSUL := ["ily", "ali", "seli"]
# Posisi kiri-atas sprite (y logis brief dikonversi; kaki di y=481, di atas DialogueBox y=508).
const POSISI_AWAL_GARASI := {
	"ily": Vector2(120, 369),  # logis (120,445)
	"ali": Vector2(65, 389),   # logis (65,455)
	"seli": Vector2(10, 380),  # logis (10,450)
}
const POSISI_DEKAT_KAPSUL := {
	"ily": Vector2(620, 369),
	"ali": Vector2(550, 389),
	"seli": Vector2(485, 380),
}
# Adegan 5 (ruang tamu Ilo saat Ali & Seli melapor): Ily di kiri Ilo, Ali & Seli di kanan menghadap mereka.
# Posisi kiri-atas sprite (y logis brief dikonversi; kaki di y 471..486, di atas DialogueBox y=508).
const POSISI_BANTUAN_ILO := {
	"ily": Vector2(380, 364),   # logis (380, 420)
	"ilo": Vector2(455, 364),   # logis (455, 420)
	"ali": Vector2(565, 379),   # logis (565, 425)
	"seli": Vector2(655, 385),  # logis (655, 435)
}
# Akhir kunjungan kedua -> lorong tengah menuju garasi kapsul.
# Koordinat anchor logis: X = kiri sprite, Y = tengah vertikal (dikurangi setengah tinggi -> position kiri-atas).
const JALUR_ILY_DEPAN_ILO := Vector2(455, 436)
const MULUT_LORONG := {
	"ily": Vector2(505, 398),
	"ali": Vector2(555, 395),
	"seli": Vector2(605, 398),
}
const TIKUNGAN_LORONG := {
	"ily": Vector2(445, 376),
	"ali": Vector2(460, 378),
	"seli": Vector2(475, 380),
}
# Adegan 7 (Perpustakaan Kota Tishri): semua nilai adalah titik kaki di viewport.
# Rombongan berada di lantai depan pagar kanan dan menghadap kiri; penjaga duduk di balik meja kiri.
const POSISI_PERPUSTAKAAN_TISHRI := {
	"penjaga": Vector2(158, 539),
	"penjaga_perpus": Vector2(158, 539),
	"ily": Vector2(355, 547),
	"ali": Vector2(415, 539),
	"seli": Vector2(475, 535),
}
const TUJUAN_LORONG_PERPUS_TAHAP_1 := {
	"ily": Vector2(310, 468),
	"ali": Vector2(365, 472),
	"seli": Vector2(420, 475),
}
const TUJUAN_LORONG_PERPUS_TAHAP_2 := {
	"ily": Vector2(195, 420),
	"ali": Vector2(195, 420),
	"seli": Vector2(195, 420),
}
const DAFTAR_LORONG_PERPUSTAKAAN := ["ily", "ali", "seli"]
const SKALA_PERPUSTAKAAN_TISHRI := 1.5
# Adegan 8 (ruang Av): titik kaki di viewport; Av di kanan menghadap rombongan di kiri.
const POSISI_RUANG_AV := {
	"av": Vector2(760, 605),
	"ily": Vector2(330, 605),
	"ali": Vector2(400, 602),
	"seli": Vector2(465, 602),
}
const SKALA_RUANG_AV := 2.25

const PETA_MATAHARI := "res://Assets/Cutscenes/prolog/adegan_2_peta_matahari.png"

# Hasil audit aset: awalan nama file per pose. Pose tanpa file akan discan di folder.
const KARAKTER := {
	"ali": {"folder": "res://Assets/Characters/player", "idle": "idle", "walk": "walk", "run": "run", "combat": "push", "hurt": "hurt"},
	"ilo": {"folder": "res://Assets/Characters/ilo", "idle": "idle", "walk": "walk", "combat": "push", "hurt": "hurt"},
	"raib": {"folder": "res://Assets/Characters/raib", "idle": "idle", "walk": "walk", "run": "run", "combat": "push", "hurt": "hurt"},
	"seli": {"folder": "res://Assets/Characters/seli", "idle": "idle", "walk": "walk", "run": "run", "combat": "push", "hurt": "hurt"},
	"ily": {"folder": "res://Assets/Characters/ily", "idle": "idle", "walk": "walk", "run": "run", "combat": "push", "hurt": "hurt"},
	"penjaga": {"folder": "res://Assets/Characters/penjaga_perpus", "idle": "penjaga_perpus_idle", "walk": "penjaga_perpus_walk", "hurt": "penjaga_perpus_hurt"},
	"penjaga_perpus": {"folder": "res://Assets/Characters/penjaga_perpus", "idle": "penjaga_perpus_idle", "walk": "penjaga_perpus_walk", "hurt": "penjaga_perpus_hurt"},
	"tamus": {"folder": "res://Assets/Characters/tamus", "idle": "idle", "walk": "walk", "run": "run", "combat": "cast", "hurt": "hurt"},
	"av": {"folder": "res://Assets/Characters/av", "idle": "idle", "walk": "walk", "hurt": "hurt"},
}
const EFEK := {
	"portal": "res://Assets/Effect/skills/tamus_portal/loop_0.png",
	"aura": "res://Assets/Effect/skills/tamus_energi_hijau/bola_loop_0.png",
	"ikat": "res://Assets/Effect/skills/tamus_energi_hijau/ikatan_0.png",
	"matahari": "res://Assets/Effect/skills/resonansi_matahari/kumpul_5.png",
}

@onready var background_picture: TextureRect = $Background/BackgroundImage
@onready var slide_image: TextureRect = $SlideImage
@onready var cast_template: Control = $CastTemplate
@onready var portal_effect: TextureRect = $CastTemplate/PortalEffect
@onready var aura_effect: TextureRect = $CastTemplate/AuraEffect
@onready var bind_effect: TextureRect = $CastTemplate/BindEffect
@onready var capsule: TextureRect = $CastTemplate/Capsule
@onready var flash_overlay: ColorRect = $FlashOverlay
@onready var fade_overlay: ColorRect = $FadeOverlay
@onready var dialogue_box: PanelContainer = $DialogueBox
@onready var inset_image: TextureRect = $InsetImage
@onready var narrative_text: RichTextLabel = $DialogueBox/MarginContainer/VBoxContainer/NarrativeText
@onready var skip_hint: Label = $DialogueBox/MarginContainer/VBoxContainer/SkipHint
@onready var bubble: PanelContainer = $Bubble
@onready var bubble_nama: Label = $Bubble/Margin/HBox/VBox/Nama
@onready var bubble_teks: RichTextLabel = $Bubble/Margin/HBox/VBox/Teks
@onready var speaker_icon: TextureRect = $Bubble/Margin/HBox/SpeakerIcon
@onready var penjaga_perpus_clip: Control = $CastTemplate/Cast/PenjagaClip
@onready var karakter := {
	"ilo": $CastTemplate/Cast/CharIlo,
	"ali": $CastTemplate/Cast/CharAli,
	"raib": $CastTemplate/Cast/CharRaib,
	"seli": $CastTemplate/Cast/CharSeli,
	"ily": $CastTemplate/Cast/CharIly,
	"penjaga": $CastTemplate/Cast/PenjagaClip/CharPenjaga,
	"penjaga_perpus": $CastTemplate/Cast/PenjagaClip/CharPenjaga,
	"tamus": $CastTemplate/Cast/CharTamus,
	"av": $CastTemplate/Cast/CharAv,
}

var _tween_teks: Tween
var _tween_adegan: Tween
var _tween_bicara: Tween
var _tween_bubble_teks: Tween
var _selesai := false
var _menunggu_dialog := false
var _konfirmasi_dialog := false
var _narasi_sedang_diketik := false
var _bubble_sedang_diketik := false
var _auto_narasi_menunggu := false
var _auto_bubble_menunggu := false
var _menunggu_manual := false
var _cooldown_input := 0.0
var _kecepatan_aktif := 1.0
var _hud: HBoxContainer
var _tombol_mode: Button
var _tombol_kecepatan: Button
var _tombol_lewati: Button
var _posisi_default := {}
var _flip_default := {}
var _skala_dasar := 1.0


func _ready() -> void:
	if background_path != "" and ResourceLoader.exists(background_path):
		background_picture.texture = load(background_path)
	slide_image.pivot_offset = slide_image.size * 0.5
	inset_image.texture = load(PETA_MATAHARI if ResourceLoader.exists(PETA_MATAHARI) else EFEK["matahari"])
	inset_image.modulate.a = 0.0
	cast_template.visible = true
	for nama in karakter:
		_posisi_default[nama] = karakter[nama].position
		_flip_default[nama] = karakter[nama].flip_h
	_pref_kecepatan = clampi(_pref_kecepatan, 0, KECEPATAN_PILIHAN.size() - 1)
	_bangun_hud()
	set_slide("", ["ali", "raib", "seli"], false, "idle")
	_terapkan_kecepatan()
	_perbarui_skip_hint()

	var player := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if player == null:
		return
	player.animation_finished.connect(_on_animasi_selesai)
	if anim_name != "" and player.has_animation(anim_name):
		player.play(anim_name)


func _process(delta: float) -> void:
	if _cooldown_input > 0.0:
		_cooldown_input = maxf(0.0, _cooldown_input - delta)
	var kecepatan := _kecepatan_efektif()
	if not is_equal_approx(kecepatan, _kecepatan_aktif):
		_terapkan_kecepatan()


# ==========================================
# HUD CUTSCENE (dibuat terprogram, bukan node scene)
# ==========================================
func _bangun_hud() -> void:
	_hud = HBoxContainer.new()
	_hud.name = "CutsceneHUD"
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_theme_constant_override("separation", 6)
	add_child(_hud)
	_hud.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_hud.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_hud.offset_right = -14.0
	_hud.offset_left = -14.0
	_hud.offset_top = 14.0
	_hud.offset_bottom = 14.0

	_tombol_mode = _buat_tombol_hud("")
	_tombol_mode.pressed.connect(_toggle_mode)
	_hud.add_child(_tombol_mode)

	_tombol_kecepatan = _buat_tombol_hud("")
	_tombol_kecepatan.pressed.connect(_ganti_kecepatan)
	_hud.add_child(_tombol_kecepatan)

	_tombol_lewati = _buat_tombol_hud("Lewati >>")
	_tombol_lewati.pressed.connect(_lewati_scene)
	_hud.add_child(_tombol_lewati)
	_perbarui_hud()


func _buat_tombol_hud(teks: String) -> Button:
	var tombol := Button.new()
	tombol.text = teks
	tombol.focus_mode = Control.FOCUS_NONE
	tombol.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tombol.add_theme_font_size_override("font_size", 13)
	tombol.add_theme_color_override("font_color", Color(0.92, 0.96, 0.94))
	tombol.add_theme_color_override("font_hover_color", Color.WHITE)
	for state in ["normal", "hover", "pressed"]:
		var kotak := StyleBoxFlat.new()
		kotak.bg_color = {
			"normal": Color(0.06, 0.09, 0.11, 0.72),
			"hover": Color(0.10, 0.16, 0.18, 0.86),
			"pressed": Color(0.14, 0.22, 0.24, 0.92),
		}[state]
		kotak.set_corner_radius_all(4)
		kotak.content_margin_left = 10
		kotak.content_margin_right = 10
		kotak.content_margin_top = 5
		kotak.content_margin_bottom = 5
		tombol.add_theme_stylebox_override(state, kotak)
	return tombol


func _perbarui_hud() -> void:
	if _tombol_mode == null:
		return
	_tombol_mode.text = "Mode: %s" % ("Manual" if _pref_manual else "Auto")
	var indeks := clampi(_pref_kecepatan, 0, KECEPATAN_PILIHAN.size() - 1)
	_tombol_kecepatan.text = "Kecepatan: %s" % LABEL_KECEPATAN[indeks]
	_tombol_lewati.disabled = not bisa_di_skip


func _perbarui_skip_hint() -> void:
	if skip_hint == null:
		return
	if _narasi_sedang_diketik or _bubble_sedang_diketik:
		skip_hint.text = "Spasi / Klik: Percepat teks"
	elif _menunggu_manual or (_menunggu_dialog and _pref_manual):
		skip_hint.text = "▼ Klik / Spasi untuk lanjut"
	else:
		skip_hint.text = "Esc / Lewati >>: Lewati cutscene"


func _toggle_mode() -> void:
	_pref_manual = not _pref_manual
	_perbarui_hud()
	if not _pref_manual:
		if not _selesai and (_menunggu_manual or _auto_narasi_menunggu or _auto_bubble_menunggu):
			_lanjutkan_timeline_otomatis()
	elif not _selesai:
		var anim := get_node_or_null("AnimationPlayer") as AnimationPlayer
		if anim and anim.is_playing():
			if _narasi_sedang_diketik and not _auto_narasi_menunggu:
				_auto_narasi_menunggu = true
				anim.pause()
				_tunggu_auto_narasi(anim)
			elif _bubble_sedang_diketik and not _auto_bubble_menunggu and not _menunggu_dialog:
				_auto_bubble_menunggu = true
				anim.pause()
				_tunggu_auto_bubble(anim)
	_perbarui_skip_hint()


func _ganti_kecepatan() -> void:
	_pref_kecepatan = (_pref_kecepatan + 1) % KECEPATAN_PILIHAN.size()
	_terapkan_kecepatan()
	_perbarui_hud()


func _kecepatan_efektif() -> float:
	if Input.is_key_pressed(KEY_CTRL) or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		return KECEPATAN_TAHAN
	return float(KECEPATAN_PILIHAN[clampi(_pref_kecepatan, 0, KECEPATAN_PILIHAN.size() - 1)])


func _terapkan_kecepatan() -> void:
	_kecepatan_aktif = _kecepatan_efektif()
	var anim := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim:
		anim.speed_scale = _kecepatan_aktif
	if _tween_teks and _tween_teks.is_valid():
		_tween_teks.set_speed_scale(_kecepatan_aktif)
	if _tween_bubble_teks and _tween_bubble_teks.is_valid():
		_tween_bubble_teks.set_speed_scale(_kecepatan_aktif)


func _lewati_scene() -> void:
	if not bisa_di_skip or _selesai:
		return
	if next_scene_path.is_empty() or not ResourceLoader.exists(next_scene_path):
		return
	_reset_state_ketik()
	_hapus_tween_adegan()
	tutup_bicara()
	_pindah_scene()


func _pindah_scene() -> void:
	if _selesai or next_scene_path.is_empty() or not ResourceLoader.exists(next_scene_path):
		return
	_selesai = true
	get_tree().call_deferred("change_scene_to_file", next_scene_path)


# Dipanggil lewat Call Method Track AnimationPlayer (argumen track selalu Array tanpa tipe).
func slide_track(image_path: String, chars: Array = [], show_portal: bool = false, pose: String = "idle") -> void:
	var daftar: Array[String] = []
	for nama in chars:
		daftar.append(String(nama))
	set_slide(image_path, daftar, show_portal, pose)


func set_slide(image_path: String, fallback_chars: Array[String] = [], show_portal: bool = false, pose: String = "idle") -> void:
	var perlu_lanjut: bool = _auto_narasi_menunggu or _auto_bubble_menunggu or _menunggu_manual
	_reset_state_ketik()
	_reset_efek()
	if perlu_lanjut and not _selesai:
		_lanjutkan_timeline_otomatis()

	if ResourceLoader.exists(image_path):
		slide_image.texture = load(image_path)
		slide_image.visible = true
		cast_template.visible = false
		return

	slide_image.visible = false
	cast_template.visible = true
	_susun_cast(fallback_chars, show_portal, pose)


func ganti_latar(path: String) -> void:
	if path != "" and ResourceLoader.exists(path):
		background_picture.texture = load(path)


func tampilkan_teks(teks: String, _durasi_ketik: float = -1.0) -> void:
	# Argumen durasi lama tetap diterima agar Call Method Track yang sudah ada
	# tetap kompatibel. Durasi aktual selalu mengikuti panjang teks.
	_auto_narasi_menunggu = false
	_hentikan_ketik_narasi()
	narrative_text.text = teks
	narrative_text.visible_ratio = 0.0
	if teks == "":
		_perbarui_skip_hint()
		return
	var duration := maxf(DURASI_KETIK_MIN, teks.length() * DETIK_PER_KARAKTER)
	_narasi_sedang_diketik = true
	_tween_teks = create_tween()
	_tween_teks.set_speed_scale(_kecepatan_efektif())
	_tween_teks.tween_property(narrative_text, "visible_ratio", 1.0, duration)
	_tween_teks.tween_callback(_selesai_ketik_narasi)
	var anim := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if _pref_manual and anim and anim.is_playing() and not _selesai:
		_auto_narasi_menunggu = true
		anim.pause()
		_tunggu_auto_narasi(anim)
	_perbarui_skip_hint()


func _susun_cast(daftar: Array[String], show_portal: bool, pose: String) -> void:
	_skala_dasar = 1.0
	var tampil: Array[TextureRect] = []
	for nama in daftar:
		var node: TextureRect = karakter.get(nama)
		var path := _path_karakter(nama, pose)
		if node == null or path == "":
			print("Cutscene: sprite '%s' (pose %s) tidak ditemukan" % [nama, pose])
			continue
		node.texture = load(path)
		if nama in ["penjaga", "penjaga_perpus"]:
			node.size = node.texture.get_size() * SKALA_PENJAGA_PERPUS
		else:
			node.size = node.texture.get_size() * SKALA_KARAKTER
		node.visible = true
		tampil.append(node)

	for node in karakter.values():
		if not tampil.has(node):
			node.visible = false

	var jumlah := tampil.size()
	var lineup_teras := show_portal and tampil.has(karakter["tamus"]) and tampil.has(karakter["raib"])
	var lineup_kejar := show_portal and daftar == DAFTAR_KEJAR
	if susun_otomatis:
		if daftar == DAFTAR_RUANG_TAMU:
			for nama in POSISI_RUANG_TAMU:
				var node: TextureRect = karakter[nama]
				node.position = POSISI_RUANG_TAMU[nama]
				node.flip_h = nama != "ilo"
		elif daftar == ["ily", "ali", "seli", "penjaga"] or daftar == ["penjaga", "ily", "ali", "seli"] or daftar == ["penjaga", "ali", "seli", "ily"] or daftar == ["ali", "seli", "ily", "penjaga"]:
			_skala_dasar = SKALA_PERPUSTAKAAN_TISHRI
			karakter["ily"].get_parent().y_sort_enabled = true
			penjaga_perpus_clip.clip_contents = false  # kaki penjaga jangan terpotong batas clip
			for nama in POSISI_PERPUSTAKAAN_TISHRI:
				if karakter.has(nama) and daftar.has(nama):
					var node: TextureRect = karakter[nama]
					var logis: Vector2 = POSISI_PERPUSTAKAAN_TISHRI[nama]
					# Konversi Y logis ke posisi top-left TextureRect (kaki di Y logis)
					node.position = Vector2(logis.x - node.size.x * 0.5, logis.y - node.size.y)
					node.pivot_offset = Vector2(node.size.x * 0.5, node.size.y)
					node.scale = Vector2.ONE * SKALA_PERPUSTAKAAN_TISHRI
					node.flip_h = nama in ["ali", "seli", "ily"]  # Rombongan menghadap kiri ke penjaga
		elif daftar == ["av", "ali", "seli", "ily"] or daftar == ["av", "ily", "ali", "seli"]:
			_skala_dasar = SKALA_RUANG_AV
			for nama in POSISI_RUANG_AV:
				if karakter.has(nama) and daftar.has(nama):
					var node: TextureRect = karakter[nama]
					var logis: Vector2 = POSISI_RUANG_AV[nama]
					node.position = Vector2(logis.x - node.size.x * 0.5, logis.y - node.size.y)
					node.pivot_offset = Vector2(node.size.x * 0.5, node.size.y)
					node.scale = Vector2.ONE * SKALA_RUANG_AV
					node.flip_h = nama == "av"
		elif lineup_teras:
			# Ali/Seli/Raib menghadap kanan ke Tamus; Tamus menghadap kiri ke mereka.
			for nama in POSISI_TERAS_TAMUS:
				var node: TextureRect = karakter[nama]
				node.position = POSISI_TERAS_TAMUS[nama]
				node.flip_h = nama == "tamus"
		elif lineup_kejar:
			# Awal pengejaran sama dengan posisi kelompok di tahap konfrontasi.
			for nama in DAFTAR_KEJAR:
				var node: TextureRect = karakter[nama]
				node.position = POSISI_TERAS_TAMUS[nama]
				node.flip_h = false
		else:
			var tengah_indeks := (jumlah - 1) * 0.5
			for i in jumlah:
				var node := tampil[i]
				node.position = Vector2(
					TENGAH_LAYAR.x + (i - tengah_indeks) * LEBAR_SLOT - node.size.x * 0.5,
					DASAR_KARAKTER - node.size.y
				)
				# Karakter pertama jadi fokus; yang lain menghadap dia, dia menghadap mereka.
				node.flip_h = i > 0

	portal_effect.visible = show_portal
	aura_effect.visible = show_portal and tampil.has(karakter["tamus"])
	if not show_portal or jumlah == 0:
		return

	var pusat := tampil[jumlah - 1].position + tampil[jumlah - 1].size * 0.5
	portal_effect.texture = load(EFEK["portal"])
	if lineup_teras or lineup_kejar:
		portal_effect.size = portal_effect.texture.get_size() * SKALA_PORTAL_TERAS
		portal_effect.position = PORTAL_POS - portal_effect.size * 0.5
	else:
		portal_effect.size = portal_effect.texture.get_size() * SKALA_PORTAL
		if not tampil.has(karakter["tamus"]):
			pusat.x += LEBAR_SLOT * 0.9
		portal_effect.position = pusat - portal_effect.size * 0.5 + Vector2(0, 20)
	aura_effect.texture = load(EFEK["aura"])
	aura_effect.size = aura_effect.texture.get_size() * SKALA_AURA
	aura_effect.position = pusat - aura_effect.size * 0.5


# Ruang tamu -> teras: Ilo tetap di sofa, Ali/Raib/Seli menghadap kanan & berlari keluar layar,
# lalu fade ke hitam. waktu_lanjut = posisi AnimationPlayer saat adegan teras dimulai (dari track prolog).
func jalan_keluar_ruang_tamu(waktu_lanjut: float = -1.0) -> void:
	var anim := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim and anim.is_playing():
		anim.pause()  # tahan timeline agar track FadeOverlay tidak menimpa fade script
	_selesai = true
	dialogue_box.visible = false
	tutup_bicara()

	_hapus_tween_adegan()
	var durasi_maks := 0.0
	_tween_adegan = create_tween().set_parallel(true).set_trans(Tween.TRANS_LINEAR)
	for nama in TUJUAN_KELUAR_RUANG_TAMU:
		var node: TextureRect = karakter[nama]
		_ganti_pose(node, nama, "walk")
		node.flip_h = false  # menghadap kanan, keluar layar
		node.scale = Vector2.ONE
		var durasi: float = DURASI_KELUAR_RUANG_TAMU[nama]
		durasi_maks = maxf(durasi_maks, durasi)
		_tween_adegan.tween_property(node, "position", TUJUAN_KELUAR_RUANG_TAMU[nama], durasi)
	fade_overlay.visible = true
	fade_overlay.color.a = 0.0
	_tween_adegan.tween_property(fade_overlay, "color:a", 1.0, DURASI_FADE_KELUAR).set_delay(durasi_maks - DURASI_FADE_KELUAR)
	await _tween_adegan.finished
	_tween_adegan = null

	for nama in TUJUAN_KELUAR_RUANG_TAMU:
		_ganti_pose(karakter[nama], nama, "idle")
	dialogue_box.visible = true
	if anim and waktu_lanjut > 0.0:
		anim.seek(waktu_lanjut - 0.05, true, true)  # update nilai saja; method track yang sudah lewat jangan diputar ulang
		anim.play()
	_selesai = false


# Teras rumah Ilo (prolog adegan 3): Ali/Seli/Raib berjalan keluar pintu, lalu portal & Tamus muncul bertahap.
func buka_teras_tamus(narasi: String = "", durasi_narasi: float = 3.9) -> void:
	_reset_efek()
	slide_image.visible = false
	cast_template.visible = true
	dialogue_box.visible = false  # narasi baru tampil setelah Tamus keluar portal

	for nama in ["ilo", "ily", "penjaga"]:
		karakter[nama].visible = false
	for nama in POSISI_MASUK_TERAS:
		var node: TextureRect = karakter[nama]
		node.position = POSISI_MASUK_TERAS[nama]
		node.flip_h = false  # menghadap kanan
		node.visible = true
		_ganti_pose(node, nama, "walk")

	# Portal & Tamus disembunyikan sejak frame pertama.
	portal_effect.texture = load(EFEK["portal"])
	portal_effect.size = portal_effect.texture.get_size() * SKALA_PORTAL_TERAS
	portal_effect.position = PORTAL_POS - portal_effect.size * 0.5
	portal_effect.pivot_offset = portal_effect.size * 0.5
	portal_effect.visible = false
	portal_effect.scale = Vector2.ZERO
	portal_effect.modulate = Color(1, 1, 1, 0.0)

	aura_effect.texture = load(EFEK["aura"])
	aura_effect.size = aura_effect.texture.get_size() * SKALA_AURA
	aura_effect.visible = false
	aura_effect.modulate = Color(1, 1, 1, 0.0)

	var tamus: TextureRect = karakter["tamus"]
	_ganti_pose(tamus, "tamus", "combat")
	tamus.position = POSISI_TAMUS_AWAL_KELUAR
	tamus.flip_h = true  # menghadap kiri ke Ali, Seli, Raib
	tamus.visible = false
	tamus.modulate = Color(1, 1, 1, 0.0)

	# Tahap 1: berjalan keluar dari dalam ruangan ke teras.
	_tween_adegan = create_tween().set_parallel(true).set_trans(Tween.TRANS_LINEAR)
	for nama in POSISI_MASUK_TERAS:
		_tween_adegan.tween_property(karakter[nama], "position", POSISI_TERAS_TAMUS[nama], 1.1)
	await _tween_adegan.finished
	_tween_adegan = null
	for nama in POSISI_MASUK_TERAS:
		_ganti_pose(karakter[nama], nama, "idle")

	# Tahap 2: portal gelap muncul.
	await get_tree().create_timer(0.2).timeout
	portal_effect.scale = Vector2(0.05, 0.05)
	portal_effect.modulate.a = 0.0
	portal_effect.visible = true
	_tween_adegan = create_tween().set_parallel(true)
	_tween_adegan.tween_property(portal_effect, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween_adegan.tween_property(portal_effect, "modulate:a", 1.0, 0.6)
	await _tween_adegan.finished
	_tween_adegan = null

	# Tahap 3: Tamus keluar dari portal (z lebih tinggi dari portal lewat urutan node Cast di atas PortalEffect).
	tamus.visible = true
	aura_effect.visible = true
	aura_effect.position = tamus.position + tamus.size * 0.5 - aura_effect.size * 0.5
	var aura_tujuan: Vector2 = POSISI_TERAS_TAMUS["tamus"] + tamus.size * 0.5 - aura_effect.size * 0.5
	_tween_adegan = create_tween().set_parallel(true)
	_tween_adegan.tween_property(tamus, "modulate:a", 1.0, 0.5)
	_tween_adegan.tween_property(tamus, "position", POSISI_TERAS_TAMUS["tamus"], 0.5)
	_tween_adegan.tween_property(aura_effect, "modulate:a", 0.6, 0.5)
	_tween_adegan.tween_property(aura_effect, "position", aura_tujuan, 0.5)
	await _tween_adegan.finished
	_tween_adegan = null

	# Tahap 4: pose siaga + narasi; bubble dialog dilanjutkan timeline sesudah ini.
	for nama in ["ali", "raib", "seli"]:
		_ganti_pose(karakter[nama], nama, "combat")
		karakter[nama].flip_h = false
	dialogue_box.visible = true
	if narasi != "":
		tampilkan_teks(narasi, durasi_narasi)


# Mengembalikan semua efek adegan ke kondisi default sebelum adegan baru.
func _reset_efek() -> void:
	_hapus_tween_adegan()
	tutup_bicara()
	inset_image.modulate.a = 0.0
	for nama in karakter:
		var node: TextureRect = karakter[nama]
		node.position = _posisi_default.get(nama, node.position)
		node.scale = Vector2.ONE
		node.modulate = Color.WHITE
		node.flip_h = _flip_default.get(nama, false)
	for node in [bind_effect, portal_effect]:
		node.scale = Vector2.ONE
		node.modulate = Color.WHITE
	aura_effect.scale = Vector2.ONE
	aura_effect.modulate = Color(1, 1, 1, 0.6)  # sama dengan default AuraEffect di scene
	aura_effect.visible = false
	bind_effect.visible = false
	capsule.visible = false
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
	# Tahan timeline di sini; sisa adegan (dialog Seli, Ali, fade, pindah scene) diurus berurutan di bawah.
	var anim := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim and anim.is_playing():
		anim.pause()
	_selesai = true

	_hapus_tween_adegan()
	_tween_adegan = create_tween()
	var mulai := true
	var tujuan := {"ali": POSISI_LARI_ALI, "seli": POSISI_LARI_SELI}
	for nama in DAFTAR_KEJAR:
		var node: TextureRect = karakter[nama]
		if not node.visible:
			continue
		_ganti_pose(node, nama, "run")
		node.flip_h = false  # menghadap kanan, masuk ke portal
		if mulai:
			_tween_adegan.tween_property(node, "position", tujuan[nama], durasi_kejar)
			mulai = false
		else:
			_tween_adegan.parallel().tween_property(node, "position", tujuan[nama], durasi_kejar)

	_siap_pivot(portal_effect)
	_tween_adegan.tween_callback(_nyalakan_flash)
	_tween_adegan.tween_property(portal_effect, "scale", Vector2.ZERO, durasi_tutup)
	_tween_adegan.parallel().tween_property(flash_overlay, "color:a", 0.0, durasi_tutup)
	await _tween_adegan.finished
	_tween_adegan = null
	portal_effect.scale = Vector2.ZERO
	portal_effect.visible = false

	# Seli bicara setelah portal tertutup; tahan sampai pemain menekan Spasi/Klik.
	bicara("seli", "Portalnya hilang... Raib sudah dibawa pergi.", 1.65)
	await _tunggu_dialog()
	bicara("ali", "Kita harus kembali ke rumah Ilo. Kita butuh bantuannya.", 1.8)
	await _tunggu_dialog()
	tutup_bicara()

	# Fade ke hitam lalu pindah ke scene berikutnya.
	_tween_adegan = create_tween()
	_tween_adegan.tween_property(fade_overlay, "color:a", 1.0, 0.9)
	await _tween_adegan.finished
	_tween_adegan = null
	if next_scene_path != "" and ResourceLoader.exists(next_scene_path):
		get_tree().call_deferred("change_scene_to_file", next_scene_path)


# Adegan 6: Ily, Ali, Seli berjalan ke kapsul di garasi Ilo, menaikinya, lalu kapsul lepas landas ke Tishri.
func adegan_kapsul_tishri(narasi: String = "", durasi_narasi: float = 4.0) -> void:
	if not cast_template.visible:
		return
	var anim := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim and anim.is_playing():
		anim.pause()  # timeline hanya pemicu; urutan adegan diatur async di bawah
	_selesai = true
	_reset_efek()
	slide_image.visible = false
	cast_template.visible = true
	dialogue_box.visible = false
	bubble.visible = false

	for nama in karakter:
		karakter[nama].visible = nama in DAFTAR_KAPSUL

	# Kapsul terparkir menghadap kanan (skala node 0.6 dari ukuran sebelumnya).
	capsule.texture = load(FOLDER_KAPSUL + "capsule_right.png")
	capsule.size = capsule.texture.get_size() * SKALA_KAPSUL
	capsule.pivot_offset = capsule.size * 0.5
	capsule.position = KAPSUL_PARKIR - capsule.size * 0.5
	capsule.scale = Vector2.ONE * SKALA_KAPSUL_KECIL
	capsule.modulate = Color.WHITE
	capsule.z_index = 0
	capsule.visible = true

	for nama in DAFTAR_KAPSUL:
		var node: TextureRect = karakter[nama]
		node.position = POSISI_AWAL_GARASI[nama]
		node.flip_h = false  # menghadap kanan ke kapsul
		node.z_index = 0
		node.modulate = Color.WHITE
		node.visible = true
		_ganti_pose(node, nama, "idle")

	# Fade-in layar dari hitam.
	fade_overlay.visible = true
	fade_overlay.color.a = 1.0
	_tween_adegan = create_tween()
	_tween_adegan.tween_property(fade_overlay, "color:a", 0.0, 0.9)
	await _tween_adegan.finished
	_tween_adegan = null

	# Tahap 1: narasi diketik sambil ketiganya berjalan mendekati kapsul.
	dialogue_box.visible = true
	if narasi != "":
		tampilkan_teks(narasi, durasi_narasi)
	for nama in DAFTAR_KAPSUL:
		_ganti_pose(karakter[nama], nama, "walk")
	_tween_adegan = create_tween().set_parallel(true).set_trans(Tween.TRANS_LINEAR)
	for nama in DAFTAR_KAPSUL:
		_tween_adegan.tween_property(karakter[nama], "position", POSISI_DEKAT_KAPSUL[nama], 1.6)
	await _tween_adegan.finished
	_tween_adegan = null
	for nama in DAFTAR_KAPSUL:
		_ganti_pose(karakter[nama], nama, "idle")

	# Auto lanjut setelah narasi selesai diketik; Manual menunggu konfirmasi pemain.
	await _tunggu_dialog()

	# Tahap 2: boarding ke titik pintu/tengah kapsul, di depan kapsul (z_index 1).
	dialogue_box.visible = false
	for nama in DAFTAR_KAPSUL:
		var node: TextureRect = karakter[nama]
		node.z_index = 1
		_ganti_pose(node, nama, "walk")
	_tween_adegan = create_tween().set_parallel(true).set_trans(Tween.TRANS_LINEAR)
	for nama in DAFTAR_KAPSUL:
		var node: TextureRect = karakter[nama]
		_tween_adegan.tween_property(node, "position", KAPSUL_PINTU - node.size * 0.5, 0.6)
	await _tween_adegan.finished
	_tween_adegan = null
	for nama in DAFTAR_KAPSUL:
		var node: TextureRect = karakter[nama]
		node.visible = false
		node.z_index = 0
		node.modulate = Color.WHITE

	# Tahap 3: kapsul melayang naik (hover lift), lalu melesat diagonal kanan-atas.
	_tween_adegan = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween_adegan.tween_property(capsule, "position", KAPSUL_HOVER - capsule.size * 0.5, 0.4)
	await _tween_adegan.finished
	_tween_adegan = null

	capsule.texture = load(FOLDER_KAPSUL + "capsule_up-right.png")
	_tween_adegan = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween_adegan.tween_property(capsule, "position", KAPSUL_TERBANG - capsule.size * 0.5, 1.3)
	await _tween_adegan.finished
	_tween_adegan = null
	capsule.visible = false

	# Tahap 4: fade-out ke hitam lalu lanjut ke adegan Perpustakaan Tishri.
	_tween_adegan = create_tween()
	_tween_adegan.tween_property(fade_overlay, "color:a", 1.0, 0.9)
	await _tween_adegan.finished
	_tween_adegan = null
	if next_scene_path != "" and ResourceLoader.exists(next_scene_path):
		get_tree().call_deferred("change_scene_to_file", next_scene_path)


func siapkan_ruang_tamu_bantuan(pose: String = "idle") -> void:
	slide_image.visible = false
	cast_template.visible = true
	_reset_efek()
	for nama in karakter:
		karakter[nama].visible = POSISI_BANTUAN_ILO.has(nama)
	for nama in POSISI_BANTUAN_ILO:
		var node: TextureRect = karakter[nama]
		node.position = POSISI_BANTUAN_ILO[nama]
		node.flip_h = nama in ["ali", "seli"]  # Ily & Ilo menghadap kanan; Ali & Seli menghadap kiri
		_ganti_pose(node, nama, pose)


func berangkat_ke_garasi_kapsul() -> void:
	var anim := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim and anim.is_playing():
		anim.pause()  # tahan timeline; sisa adegan (lorong, fade, pindah scene) diurus di bawah
	_selesai = true
	_hapus_tween_adegan()
	_hentikan_ketik_narasi()
	inset_image.modulate.a = 0.0
	dialogue_box.visible = false
	tutup_bicara()

	# Ilo tetap diam di ruang tamu; y-sort membuat yang masuk lorong (Y lebih kecil) tergambar di belakangnya.
	var ilo: TextureRect = karakter["ilo"]
	ilo.get_parent().y_sort_enabled = true
	ilo.visible = true
	var daftar := ["ily", "ali", "seli"]
	var posisi_mulut := {}
	var posisi_akhir := {}
	for nama in daftar:
		var node: TextureRect = karakter[nama]
		node.visible = true
		node.modulate = Color.WHITE
		node.scale = Vector2.ONE
		_ganti_pose(node, nama, "walk")
		node.pivot_offset = Vector2(node.size.x * 0.5, node.size.y)  # mengecil dari kaki
		posisi_mulut[nama] = MULUT_LORONG[nama] - Vector2(0, node.size.y * 0.5)
		posisi_akhir[nama] = TIKUNGAN_LORONG[nama] - Vector2(0, node.size.y * 0.5)

	var ily: TextureRect = karakter["ily"]
	var awal_ily := ily.position
	var depan_ilo: Vector2 = JALUR_ILY_DEPAN_ILO - Vector2(0, ily.size.y * 0.5)
	var geser_ily := func(t: float) -> void:
		if t < 0.5:
			ily.position = awal_ily.lerp(depan_ilo, t * 2.0)
		else:
			ily.position = depan_ilo.lerp(posisi_mulut["ily"], (t - 0.5) * 2.0)

	# Tahap 1 (0.9 dtk): Ily melingkar lewat depan Ilo lalu masuk mulut lorong; Ali & Seli langsung masuk.
	_tween_adegan = create_tween().set_parallel(true)
	_tween_adegan.tween_method(geser_ily, 0.0, 1.0, 0.9)
	_tween_adegan.tween_property(karakter["ali"], "position", posisi_mulut["ali"], 0.9)
	_tween_adegan.tween_property(karakter["seli"], "position", posisi_mulut["seli"], 0.9)
	await _tween_adegan.finished
	_tween_adegan = null

	# Tahap 2 (1.0 dtk): tanpa jeda berbelok ke tikungan kiri, masuk lebih dalam, mengecil, lalu memudar di paruh akhir.
	for nama in daftar:
		karakter[nama].flip_h = true  # menghadap kiri mengikuti belokan lorong
	_tween_adegan = create_tween().set_parallel(true)
	for nama in daftar:
		var node: TextureRect = karakter[nama]
		_tween_adegan.tween_property(node, "position", posisi_akhir[nama], 1.0)
		_tween_adegan.tween_property(node, "scale", Vector2(0.78, 0.78), 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_tween_adegan.tween_property(node, "modulate:a", 0.0, 0.5).set_delay(0.5)
	await _tween_adegan.finished
	_tween_adegan = null
	for nama in daftar:
		karakter[nama].visible = false

	# Fade-out ke hitam, pulihkan skala/alpha (tersembunyi), lalu lanjut ke Adegan 6 (garasi kapsul).
	fade_overlay.visible = true
	fade_overlay.color.a = 0.0
	_tween_adegan = create_tween()
	_tween_adegan.tween_property(fade_overlay, "color:a", 1.0, 0.9)
	await _tween_adegan.finished
	_tween_adegan = null
	for nama in daftar:
		var node: TextureRect = karakter[nama]
		node.scale = Vector2.ONE
		node.modulate = Color.WHITE
	if next_scene_path != "" and ResourceLoader.exists(next_scene_path):
		get_tree().call_deferred("change_scene_to_file", next_scene_path)


func masuk_lorong_perpustakaan() -> void:
	var anim := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim and anim.is_playing():
		anim.pause()  # perjalanan dan fade menggantikan sisa timeline adegan ini
	_selesai = true
	_menunggu_dialog = false
	_hapus_tween_adegan()
	_hentikan_ketik_narasi()
	dialogue_box.visible = false
	tutup_bicara()

	# Sorting berdasarkan kaki menjaga karakter yang lebih masuk lorong tetap berada di belakang.
	karakter["ily"].get_parent().y_sort_enabled = true
	for nama in DAFTAR_LORONG_PERPUSTAKAAN:
		var node: TextureRect = karakter[nama]
		node.visible = true
		node.scale = Vector2.ONE * SKALA_PERPUSTAKAAN_TISHRI
		node.modulate = Color.WHITE
		_ganti_pose(node, nama, "idle")
		node.flip_h = true  # berjalan ke kiri, menuju bukaan lorong
		node.pivot_offset = Vector2(node.size.x * 0.5, node.size.y)  # mengecil dari kaki
		var awal: Vector2 = POSISI_PERPUSTAKAAN_TISHRI[nama]
		node.position = Vector2(awal.x - node.size.x * 0.5, awal.y - node.size.y)

	# Tahap 1: berjalan menyusuri selasar ke area depan meja/lorong kiri.
	for nama in DAFTAR_LORONG_PERPUSTAKAAN:
		_ganti_pose(karakter[nama], nama, "walk")
	_tween_adegan = create_tween().set_parallel(true).set_trans(Tween.TRANS_LINEAR)
	for nama in DAFTAR_LORONG_PERPUSTAKAAN:
		var node: TextureRect = karakter[nama]
		var tujuan: Vector2 = TUJUAN_LORONG_PERPUS_TAHAP_1[nama]
		_tween_adegan.tween_property(node, "position", Vector2(tujuan.x - node.size.x * 0.5, tujuan.y - node.size.y), 1.6)
	await _tween_adegan.finished
	_tween_adegan = null

	# Tahap 2: berbelok masuk ke bukaan lorong, mengecil dan memudar secara paralel.
	_tween_adegan = create_tween().set_parallel(true).set_trans(Tween.TRANS_LINEAR)
	for nama in DAFTAR_LORONG_PERPUSTAKAAN:
		var node: TextureRect = karakter[nama]
		var tujuan: Vector2 = TUJUAN_LORONG_PERPUS_TAHAP_2[nama]
		_tween_adegan.tween_property(node, "position", Vector2(tujuan.x - node.size.x * 0.5, tujuan.y - node.size.y), 1.0)
		_tween_adegan.tween_property(node, "scale", Vector2.ONE * 0.8 * SKALA_PERPUSTAKAAN_TISHRI, 1.0)
		_tween_adegan.tween_property(node, "modulate:a", 0.0, 1.0)
	await _tween_adegan.finished
	_tween_adegan = null

	for nama in DAFTAR_LORONG_PERPUSTAKAAN:
		var node: TextureRect = karakter[nama]
		node.visible = false
		node.scale = Vector2.ONE * SKALA_PERPUSTAKAAN_TISHRI
		node.modulate = Color.WHITE

	# Fade-out setelah rombongan menghilang, lalu lanjut ke ruangan Av.
	fade_overlay.visible = true
	fade_overlay.color.a = 0.0
	_tween_adegan = create_tween()
	_tween_adegan.tween_property(fade_overlay, "color:a", 1.0, 0.9)
	await _tween_adegan.finished
	_tween_adegan = null
	for nama in DAFTAR_LORONG_PERPUSTAKAAN:
		karakter[nama].scale = Vector2.ONE * SKALA_PERPUSTAKAAN_TISHRI
		karakter[nama].modulate.a = 1.0
	penjaga_perpus_clip.clip_contents = false
	if next_scene_path != "" and ResourceLoader.exists(next_scene_path):
		get_tree().call_deferred("change_scene_to_file", next_scene_path)


# Adegan 8: aura putih lembut di sekitar Av + peta kuno Klan Matahari di InsetImage.
func buka_peta_matahari(aktif: bool) -> void:
	if not cast_template.visible:
		return
	inset_image.modulate.a = 0.9 if aktif else 0.0
	var av: TextureRect = karakter.get("av")
	aura_effect.visible = aktif and av != null and av.visible
	if not aura_effect.visible:
		return
	var tex: Texture2D = load(EFEK["matahari"])
	aura_effect.texture = tex
	aura_effect.size = tex.get_size()
	var pusat_av := av.position + Vector2(av.size.x * 0.5, av.size.y) - Vector2(0, av.size.y * 0.5 * av.scale.y)
	aura_effect.position = pusat_av - aura_effect.size * 0.5
	aura_effect.modulate = Color(1, 1, 1, 0.4)


func _tunggu_dialog() -> void:
	_menunggu_dialog = true
	_konfirmasi_dialog = false
	_mulai_cooldown_input()
	_perbarui_skip_hint()
	while is_inside_tree() and not _konfirmasi_dialog:
		if not _pref_manual and not _narasi_sedang_diketik and not _bubble_sedang_diketik:
			break
		await get_tree().process_frame
	_menunggu_dialog = false
	_konfirmasi_dialog = false
	_perbarui_skip_hint()


func _tunggu_auto_narasi(anim: AnimationPlayer) -> void:
	# Jeda baca sudah disediakan jarak antar-track; cukup tunggu ketikan selesai.
	while _narasi_sedang_diketik and is_inside_tree():
		await get_tree().process_frame
	if not _auto_narasi_menunggu or not is_inside_tree():
		return
	if _pref_manual:
		_menunggu_manual = true
		_perbarui_skip_hint()
		while _auto_narasi_menunggu and _pref_manual and is_inside_tree():
			await get_tree().process_frame
		if not _auto_narasi_menunggu:
			return
		_menunggu_manual = false
	_auto_narasi_menunggu = false
	_perbarui_skip_hint()
	if is_instance_valid(anim):
		anim.play()


func _tunggu_auto_bubble(anim: AnimationPlayer) -> void:
	while _bubble_sedang_diketik and is_inside_tree():
		await get_tree().process_frame
	if not _auto_bubble_menunggu or not is_inside_tree():
		return
	if _pref_manual:
		_menunggu_manual = true
		_perbarui_skip_hint()
		while _auto_bubble_menunggu and _pref_manual and is_inside_tree():
			await get_tree().process_frame
		if not _auto_bubble_menunggu:
			return
		_menunggu_manual = false
	_auto_bubble_menunggu = false
	_perbarui_skip_hint()
	if is_instance_valid(anim):
		anim.play()


func _lanjutkan_timeline_otomatis() -> void:
	_auto_narasi_menunggu = false
	_auto_bubble_menunggu = false
	_menunggu_manual = false
	_perbarui_skip_hint()
	var anim := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim and not anim.is_playing():
		anim.play()


func _reset_state_ketik() -> void:
	if _tween_teks and _tween_teks.is_valid():
		_tween_teks.kill()
	_tween_teks = null
	if _tween_bubble_teks and _tween_bubble_teks.is_valid():
		_tween_bubble_teks.kill()
	_tween_bubble_teks = null
	_narasi_sedang_diketik = false
	_bubble_sedang_diketik = false
	_auto_narasi_menunggu = false
	_auto_bubble_menunggu = false
	_menunggu_manual = false
	_konfirmasi_dialog = false
	_perbarui_skip_hint()


func _mulai_cooldown_input() -> void:
	_cooldown_input = COOLDOWN_INPUT


func _hentikan_ketik_narasi() -> void:
	if _tween_teks and _tween_teks.is_valid():
		_tween_teks.kill()
	_tween_teks = null
	_narasi_sedang_diketik = false
	_perbarui_skip_hint()


func _selesai_ketik_narasi() -> void:
	_narasi_sedang_diketik = false
	_tween_teks = null
	_mulai_cooldown_input()
	_perbarui_skip_hint()


func _selesaikan_ketik_bubble() -> void:
	if _tween_bubble_teks and _tween_bubble_teks.is_valid():
		_tween_bubble_teks.kill()
	_tween_bubble_teks = null
	_bubble_sedang_diketik = false
	bubble.modulate.a = 1.0
	bubble_teks.visible_ratio = 1.0
	_mulai_cooldown_input()
	_perbarui_skip_hint()


func _nyalakan_flash() -> void:
	flash_overlay.color.a = 220.0 / 255.0


# Adegan 5: lonjakan panik 2x saat Ali & Seli menceritakan penculikan.
func animasi_cerita_tergesa() -> void:
	if not cast_template.visible:
		return
	var ali: TextureRect = karakter["ali"]
	var seli: TextureRect = karakter["seli"]
	var dasar := {"ali": ali.position.y, "seli": seli.position.y}

	_hapus_tween_adegan()
	_tween_adegan = create_tween().set_loops(2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween_adegan.tween_property(ali, "position:y", dasar["ali"] - 9.0, 0.12)
	_tween_adegan.parallel().tween_property(seli, "position:y", dasar["seli"] - 9.0, 0.12)
	_tween_adegan.tween_property(ali, "position:y", dasar["ali"], 0.12)
	_tween_adegan.parallel().tween_property(seli, "position:y", dasar["seli"], 0.12)


# Bubble percakapan + close-up singkat ke karakter yang sedang bicara.
# Tanpa template cast (ilustrasi PNG penuh), bubble muncul di tengah atas.
func bicara(nama: String, teks: String, _durasi_ketik: float = -1.0) -> void:
	# Hentikan typewriter sebelumnya sebelum memasang baris baru.
	_auto_bubble_menunggu = false
	if _tween_bubble_teks and _tween_bubble_teks.is_valid():
		_tween_bubble_teks.kill()
	_tween_bubble_teks = null
	_bubble_sedang_diketik = false
	var kunci := nama.to_lower()
	var node: TextureRect = karakter.get(kunci)
	var di_panggung: bool = cast_template.visible and node != null and node.visible
	if not cast_template.visible:
		var path_icon := _path_karakter(kunci, "idle")
		speaker_icon.visible = path_icon != ""
		if speaker_icon.visible:
			speaker_icon.texture = load(path_icon)
	else:
		speaker_icon.visible = false
	if di_panggung:
		_sorot(node)
		var lebar_bubble: float = bubble.size.x if bubble.size.x > 0.0 else LEBAR_BUBBLE
		var tinggi_bubble: float = bubble.size.y if bubble.size.y > 0.0 else TINGGI_BUBBLE
		var pusat_x := node.position.x + node.size.x * 0.5
		# Atas visual ikut skala close-up (pivot di kaki), agar bubble tidak menutupi kepala.
		var skala_puncak := maxf(node.scale.y, _skala_dasar * SKALA_CLOSEUP)
		var atas_visual := node.position.y + node.pivot_offset.y * (1.0 - skala_puncak)
		bubble.position = Vector2(
			clampf(pusat_x - lebar_bubble * 0.5, 24.0, TENGAH_LAYAR.x * 2.0 - lebar_bubble - 24.0),
			clampf(atas_visual - tinggi_bubble - 18.0, 10.0, 260.0)
		)
	else:
		var lebar_bubble: float = bubble.size.x if bubble.size.x > 0.0 else LEBAR_BUBBLE
		bubble.position = Vector2(clampf(TENGAH_LAYAR.x - lebar_bubble * 0.5, 24.0, TENGAH_LAYAR.x * 2.0 - lebar_bubble - 24.0), 10.0)

	bubble_nama.text = nama.capitalize()
	bubble_teks.text = teks
	bubble_teks.visible_ratio = 0.0
	bubble.modulate.a = 0.0
	bubble.visible = true
	var duration := maxf(DURASI_KETIK_MIN, teks.length() * DETIK_PER_KARAKTER)
	_bubble_sedang_diketik = true
	_tween_bubble_teks = create_tween()
	_tween_bubble_teks.set_speed_scale(_kecepatan_efektif())
	_tween_bubble_teks.tween_property(bubble, "modulate:a", 1.0, 0.15)
	_tween_bubble_teks.tween_property(bubble_teks, "visible_ratio", 1.0, duration)
	_tween_bubble_teks.tween_callback(_selesai_ketik_bubble)
	var anim := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if _pref_manual and anim and anim.is_playing() and not _menunggu_dialog and not _selesai:
		_auto_bubble_menunggu = true
		anim.pause()
		_tunggu_auto_bubble(anim)
	_perbarui_skip_hint()


func _selesai_ketik_bubble() -> void:
	_bubble_sedang_diketik = false
	_tween_bubble_teks = null
	_mulai_cooldown_input()
	_perbarui_skip_hint()


func tutup_bicara() -> void:
	bubble.visible = false
	speaker_icon.visible = false
	var bubble_menunggu := _auto_bubble_menunggu
	_auto_bubble_menunggu = false
	if _menunggu_manual and bubble_menunggu and not _auto_narasi_menunggu:
		_menunggu_manual = false
	if _tween_bubble_teks and _tween_bubble_teks.is_valid():
		_tween_bubble_teks.kill()
		_tween_bubble_teks = null
	_bubble_sedang_diketik = false
	if _tween_bicara:
		_tween_bicara.kill()
		_tween_bicara = null
	for node in karakter.values():
		node.scale = Vector2.ONE * _skala_dasar
	_perbarui_skip_hint()


# Close-up: sprite pembicara membesar dari titik kaki, yang lain kembali normal.
func _sorot(node: TextureRect) -> void:
	if _tween_bicara:
		_tween_bicara.kill()
	for n in karakter.values():
		n.scale = Vector2.ONE * _skala_dasar
	node.pivot_offset = Vector2(node.size.x * 0.5, node.size.y)
	_tween_bicara = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween_bicara.tween_property(node, "scale", Vector2.ONE * SKALA_CLOSEUP * _skala_dasar, 0.25)


func _ganti_pose(node: TextureRect, nama: String, pose: String) -> void:
	var path := _path_karakter(nama, pose)
	if node != null and path != "":
		node.texture = load(path)
		node.size = node.texture.get_size() * SKALA_KARAKTER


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


func _input(event: InputEvent) -> void:
	if not bisa_di_skip:
		return
	# Skip seluruh cutscene: Esc / ui_cancel.
	var skip: bool = (
		event.is_action_pressed("ui_cancel") or
		(event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE)
	)
	if skip:
		get_viewport().set_input_as_handled()
		_lewati_scene()
		return
	# Klik kiri di area HUD tidak boleh dianggap klik layar.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _hud and _hud.get_global_rect().has_point(event.position):
			return
	# Input lanjut sama dengan DialogueBox di map gameplay: Spasi, Enter, atau klik kiri.
	var lanjut: bool = (
		event.is_action_pressed("ui_accept") or
		(event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE) or
		(event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	)
	if not lanjut:
		return

	get_viewport().set_input_as_handled()
	if _cooldown_input > 0.0:
		return
	_lanjut()


func _on_animasi_selesai(_nama: StringName) -> void:
	if _selesai:
		return
	if _pref_manual and _menunggu_manual:
		return
	# Auto tidak menunggu klik: tuntaskan teks yang masih berjalan lalu pindah scene.
	if _narasi_sedang_diketik:
		_hentikan_ketik_narasi()
		narrative_text.visible_ratio = 1.0
		_mulai_cooldown_input()
	if _bubble_sedang_diketik:
		_selesaikan_ketik_bubble()
	if _pref_manual and _menunggu_manual:
		return
	_pindah_scene()


func _lanjut() -> void:
	if _menunggu_dialog:
		if bubble.visible:
			# Klik pertama saat teks bubble masih diketik: selesaikan dulu 100%.
			if _bubble_sedang_diketik:
				_selesaikan_ketik_bubble()
				return
		elif _narasi_sedang_diketik:
			# Tunggu pembacaan narasi: klik pertama menuntaskan ketikan.
			_hentikan_ketik_narasi()
			narrative_text.visible_ratio = 1.0
			_mulai_cooldown_input()
			return
		_konfirmasi_dialog = true
		dialog_dikonfirmasi.emit()
		return
	if _selesai:
		return
	# Tekan pertama: selesaikan efek ketik.
	if bubble.visible and _bubble_sedang_diketik:
		_selesaikan_ketik_bubble()
		return
	if _narasi_sedang_diketik:
		_hentikan_ketik_narasi()
		narrative_text.visible_ratio = 1.0
		_mulai_cooldown_input()
		return
	# Mode Manual: lanjutkan timeline yang sedang menunggu. Mode Auto berjalan sendiri.
	if _auto_narasi_menunggu or _auto_bubble_menunggu:
		if _menunggu_manual or _pref_manual:
			_lanjutkan_timeline_otomatis()
		return
