extends CanvasLayer

# ==========================================================================
# CATATAN AUDIO: semua tambahan audio diberi tanda "# AUDIO" supaya mudah dicari.
# Logika cutscene yang lama tidak diubah. File audio yang belum ada dilewati
# tanpa error, jadi Anda bisa menambah file satu per satu.
# ==========================================================================

signal dialog_dikonfirmasi

@export_file("*.tscn") var next_scene_path: String = ""
@export_file("*.png", "*.jpg", "*.jpeg") var background_path: String = ""
@export var anim_name: String = "play_cutscene"
@export var bisa_di_skip: bool = true
# Matikan untuk mengatur posisi & flip_h karakter sendiri lewat drag di editor 2D.
@export var susun_otomatis: bool = true
# AUDIO: musik per scene. Isi lewat Inspector (seret file dari FileSystem). Kosong = tanpa musik.
@export_file("*.mp3", "*.ogg", "*.wav") var musik_awal_path: String = "res://Assets/audio/audio konflik/adegan 1/village-hearth-harp-389cb499.mp3"
@export_file("*.mp3", "*.ogg", "*.wav") var musik_tegang_path: String = "res://Assets/audio/audio konflik/adegan3/echoes_of_lumen-ominous-music-595730.mp3"
@export_file("*.mp3", "*.ogg", "*.wav") var musik_penculikan_path: String = "res://Assets/audio/audio konflik/adegan 4/universfield-dramatic-atmosphere-143198.mp3"
@export_file("*.mp3", "*.ogg", "*.wav") var musik_kejar_path: String = "res://Assets/audio/audio konflik/adegan 5 konflik/leberch-dramatic-tension-375423.mp3"
@export_file("*.mp3", "*.ogg", "*.wav") var musik_kapsul_path: String = "res://Assets/audio/audio konflik/adegan 6 konflik/sonican-optimistic-music-hopeful-loop-2-520368.mp3"
@export_file("*.mp3", "*.ogg", "*.wav") var musik_perpustakaan_path: String = "res://Assets/audio/audio konflik/adegan 7/sub_clair-mysterious-622990.mp3"
@export_file("*.mp3", "*.ogg", "*.wav") var musik_ruang_av_path: String = "res://Assets/audio/audio konflik/8/onedaneira-dreaming-648689.mp3"
@export_file("*.mp3", "*.ogg", "*.wav") var musik_peta_petualangan_path: String = "res://Assets/audio/audio konflik/9/atlasaudio-adventure-adventure-music-593030.mp3"
@export_file("*.mp3", "*.ogg", "*.wav") var audio_aura_av_path: String = ""

# Preferensi pemutar bertahan antar scene cutscene selama sesi berjalan.
static var _pref_manual: bool = false
static var _pref_kecepatan: int = 0
const KECEPATAN_PILIHAN := [1.0, 1.5, 2.0]
const LABEL_KECEPATAN := ["1x", "1.5x", "2x"]
const KECEPATAN_TAHAN := 3.0

const TENGAH_LAYAR := Vector2(576, 324)
const DASAR_KARAKTER := 500.0
const SKALA_KARAKTER := 1.0
const LEBAR_SLOT := 78.0
const DAFTAR_RUANG_TAMU := ["ilo", "ali", "raib", "seli"]
const POSISI_RUANG_TAMU := {
	"ilo": Vector2(151, 359),
	"ali": Vector2(283, 386),
	"raib": Vector2(334, 361),
	"seli": Vector2(399, 382),
}
const POSISI_TERAS_TAMUS := {
	"ali": Vector2(228, 389),
	"seli": Vector2(298, 384),
	"raib": Vector2(368, 376),
	"tamus": Vector2(742, 364),
}
const POSISI_MASUK_TERAS := {
	"ali": Vector2(88, 389),
	"seli": Vector2(158, 384),
	"raib": Vector2(228, 376),
}
const POSISI_TAMUS_AWAL_KELUAR := Vector2(777, 364)
const DAFTAR_KEJAR := ["ali", "seli"]
const PORTAL_POS := Vector2(820, 435)
const SKALA_PORTAL := 1.5
const SKALA_PORTAL_TERAS := 1.25
const POSISI_LARI_SELI := Vector2(774, 383)
const POSISI_LARI_ALI := Vector2(703, 399)
const TUJUAN_KELUAR_RUANG_TAMU := {
	"seli": Vector2(1220, 455),
	"raib": Vector2(1220, 445),
	"ali": Vector2(1220, 460),
}
const DURASI_KELUAR_RUANG_TAMU := {"seli": 2.6, "raib": 2.8, "ali": 3.0}
const DURASI_FADE_KELUAR := 0.5
const SKALA_AURA := 3.0
const SKALA_PENJAGA_PERPUS := 0.06
const LEBAR_BUBBLE := 400.0
const TINGGI_BUBBLE := 110.0
const SKALA_CLOSEUP := 1.35
const DETIK_PER_KARAKTER := 0.012
const DURASI_KETIK_MIN := 0.3
const COOLDOWN_INPUT := 0.15
const SKALA_KAPSUL := 0.20
const SKALA_KAPSUL_KECIL := 0.6
const FOLDER_KAPSUL := "res://Assets/Effect/skills/capsule/"
const KAPSUL_PARKIR := Vector2(760, 425)
const KAPSUL_HOVER := Vector2(760, 400)
const KAPSUL_TERBANG := Vector2(1260, 180)
const KAPSUL_PINTU := Vector2(760, 430)
const DAFTAR_KAPSUL := ["ily", "ali", "seli"]
const POSISI_AWAL_GARASI := {
	"ily": Vector2(120, 369),
	"ali": Vector2(65, 389),
	"seli": Vector2(10, 380),
}
const POSISI_DEKAT_KAPSUL := {
	"ily": Vector2(620, 369),
	"ali": Vector2(550, 389),
	"seli": Vector2(485, 380),
}
const POSISI_BANTUAN_ILO := {
	"ily": Vector2(380, 364),
	"ilo": Vector2(455, 364),
	"ali": Vector2(565, 379),
	"seli": Vector2(655, 385),
}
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
const POSISI_RUANG_AV := {
	"av": Vector2(760, 605),
	"ily": Vector2(330, 605),
	"ali": Vector2(400, 602),
	"seli": Vector2(465, 602),
}
const SKALA_RUANG_AV := 2.25

const PETA_MATAHARI := "res://Assets/Cutscenes/prolog/adegan_2_peta_matahari.png"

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

const AUDIO_BLIP := "res://Assets/audio/audio konflik/freesound_community-medium-text-blip-14855.mp3"
const AUDIO_KLIK := "res://Assets/audio/sfx/ui_click.ogg"
const AUDIO_PORTAL := "res://Assets/audio/audio konflik/portal/dragon-studio-sci-fi-portal-jump-05-416165.mp3"
const AUDIO_PORTAL_TUTUP := "res://Assets/audio/audio konflik/portal/dragon-studio-sci-fi-portal-jump-04-416161.mp3"
const AUDIO_ENERGI := "res://Assets/audio/audio konflik/adegan3/hijau/freeeverythingxx-dark-energy-horror-268581.mp3"
const AUDIO_LANGKAH := "res://Assets/audio/audio konflik/Langkah di lantai marmer/freesound_community-footsteps-in-a-hallway-47842.mp3"
const AUDIO_LARI := "res://Assets/audio/audio konflik/adegan 4/lari/freeeverythingxx-running-on-concrete-268478.mp3"
const AUDIO_WHOOSH := "res://Assets/audio/audio konflik/masuk portal/yodguard-warp-magic-6-382387.mp3"
const AUDIO_BUKA_PETA := "res://Assets/audio/audio konflik/buka peta/makigai_maimai-paper-245786.mp3"
const AUDIO_PENANDA_PETA := "res://Assets/audio/sfx/map_marker.ogg"

const MUSIK_SLIDE := {
	"adegan_1": "res://Assets/audio/audio konflik/adegan 1/village-hearth-harp-389cb499.mp3",
	"adegan_3": "res://Assets/audio/audio konflik/adegan3/echoes_of_lumen-ominous-music-595730.mp3",
	"adegan_4": "res://Assets/audio/audio konflik/adegan 4/universfield-dramatic-atmosphere-143198.mp3",
	"adegan_5": "res://Assets/audio/audio konflik/adegan 5 konflik/leberch-dramatic-tension-375423.mp3",
	"adegan_8": "res://Assets/audio/audio konflik/8/onedaneira-dreaming-648689.mp3",
	"adegan_9": "res://Assets/audio/audio konflik/9/atlasaudio-adventure-adventure-music-593030.mp3",
	"slide_9": "res://Assets/audio/audio konflik/9/atlasaudio-adventure-adventure-music-593030.mp3",
}
const MUSIK_FUNGSI := {
	"kejar_portal": "res://Assets/audio/audio konflik/adegan 5 konflik/leberch-dramatic-tension-375423.mp3",
	"kapsul": "res://Assets/audio/audio konflik/adegan 6 konflik/sonican-optimistic-music-hopeful-loop-2-520368.mp3",
	"peta_petualangan": "",
}

const VOLUME_MUSIK_AWAL_DB := -30.0
const VOLUME_MUSIK_TEGANG_DB := -15.0
const VOLUME_MUSIK_PENCULIKAN_DB := -13.0
const VOLUME_MUSIK_KEJAR_DB := -11.0
const VOLUME_MUSIK_BANTUAN_DB := -16.0
const VOLUME_MUSIK_KAPSUL_DB := -14.0
const VOLUME_MUSIK_PERPUSTAKAAN_DB := -17.0
const VOLUME_MUSIK_RUANG_AV_DB := -17.5
const VOLUME_MUSIK_PETA_PETUALANGAN_DB := -13.5
const VOLUME_ENERGI_DB := -14.0
const VOLUME_AURA_AV_DB := -18.0
const PITCH_MUSIK_KEJAR_FALLBACK := 1.18
const VOLUME_BLIP_DB := -18.0
const OFFSET_SFX_DB := -8.0
const DURASI_CROSSFADE_MUSIK := 2.0
const BLIP_SETIAP := 2
const NADA_NARASI := 0.9
const NADA_SUARA := {
	"ilo": 0.85, "ali": 1.0, "raib": 1.12, "seli": 1.28, "ily": 1.05,
	"tamus": 0.75, "av": 0.9, "penjaga": 0.95, "penjaga_perpus": 0.95,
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
var _tween_peta: Tween
var _tween_aura_av: Tween
var _selesai := false
var _sedang_pindah_scene := false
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

var _musik_a: AudioStreamPlayer
var _musik_b: AudioStreamPlayer
var _darurat_player: AudioStreamPlayer
var _musik_aktif_slot := "a"
var _tween_musik: Tween
var _musik_tegang_mulai := false
var _musik_penculikan_mulai := false
var _musik_kejar_mulai := false
var _musik_bantuan_mulai := false
var _musik_kapsul_mulai := false
var _musik_perpustakaan_mulai := false
var _musik_ruang_av_mulai := false
var _musik_peta_petualangan_mulai := false
var _peta_audio_sudah_diputar := false
var _rute_generasi := 0
var _musik_terakhir_path := ""
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_indeks := 0
var _blip_pool: Array[AudioStreamPlayer] = []
var _blip_indeks := 0
var _langkah_player: AudioStreamPlayer
var _energi_player: AudioStreamPlayer
var _aura_av_player: AudioStreamPlayer
var _langkah_generasi := 0
var _blip_narasi_terakhir := 0
var _blip_bubble_terakhir := 0
var _nada_bubble := 1.0
var _cache_audio := {}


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
	_siapkan_audio()
	set_slide("", ["ali", "raib", "seli"], false, "idle")
	_terapkan_kecepatan()
	_perbarui_skip_hint()

	var player := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if player == null:
		return
	player.animation_finished.connect(_on_animasi_selesai)
	if anim_name != "" and player.has_animation(anim_name):
		player.play(anim_name)


func _exit_tree() -> void:
	_rute_generasi += 1
	_hentikan_semua_musik()
	_hentikan_blip()
	_hentikan_langkah()
	_hentikan_energi()
	_hentikan_aura_av()


func _process(delta: float) -> void:
	if _cooldown_input > 0.0:
		_cooldown_input = maxf(0.0, _cooldown_input - delta)
	var kecepatan := _kecepatan_efektif()
	if not is_equal_approx(kecepatan, _kecepatan_aktif):
		_terapkan_kecepatan()
	_perbarui_blip_teks()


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
	_tombol_lewati.disabled = not bisa_di_skip or _sedang_pindah_scene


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
	_putar_sfx(AUDIO_KLIK, -8.0)
	_pref_manual = not _pref_manual
	_perbarui_hud()
	if not _pref_manual:
		if not _sedang_pindah_scene and (_menunggu_manual or _auto_narasi_menunggu or _auto_bubble_menunggu):
			_lanjutkan_timeline_otomatis()
	elif not _sedang_pindah_scene:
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
	_putar_sfx(AUDIO_KLIK, -8.0)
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
	if not bisa_di_skip or _sedang_pindah_scene:
		return
	if next_scene_path.is_empty() or not ResourceLoader.exists(next_scene_path):
		return
	_putar_sfx(AUDIO_WHOOSH, -6.0)
	_reset_state_ketik()
	_hapus_tween_adegan()
	tutup_bicara()
	_pindah_scene()


func _pindah_scene() -> void:
	if _sedang_pindah_scene or next_scene_path.is_empty() or not ResourceLoader.exists(next_scene_path):
		return
	_sedang_pindah_scene = true
	_selesai = true
	_perbarui_hud()
	_rute_generasi += 1
	_hentikan_semua_musik()
	_hentikan_blip()
	_hentikan_langkah()
	_hentikan_energi()
	_hentikan_aura_av()
	get_tree().call_deferred("change_scene_to_file", next_scene_path)


func slide_track(image_path: String, chars: Array = [], show_portal: bool = false, pose: String = "idle") -> void:
	var daftar: Array[String] = []
	for nama in chars:
		daftar.append(String(nama))
	set_slide(image_path, daftar, show_portal, pose)


func set_slide(image_path: String, fallback_chars: Array[String] = [], show_portal: bool = false, pose: String = "idle") -> void:
	var perlu_lanjut: bool = _auto_narasi_menunggu or _auto_bubble_menunggu or _menunggu_manual
	_reset_state_ketik()
	_reset_efek()
	if perlu_lanjut and not _sedang_pindah_scene:
		_lanjutkan_timeline_otomatis()

	if ResourceLoader.exists(image_path):
		_putar_musik_untuk_slide(image_path)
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
	_hentikan_langkah()
	_auto_narasi_menunggu = false
	_hentikan_ketik_narasi()
	narrative_text.text = teks
	narrative_text.visible_ratio = 0.0
	_blip_narasi_terakhir = 0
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
	if _pref_manual and anim and anim.is_playing() and not _sedang_pindah_scene:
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
			_mulai_musik_perpustakaan()
			_skala_dasar = SKALA_PERPUSTAKAAN_TISHRI
			karakter["ily"].get_parent().y_sort_enabled = true
			penjaga_perpus_clip.clip_contents = false
			for nama in POSISI_PERPUSTAKAAN_TISHRI:
				if karakter.has(nama) and daftar.has(nama):
					var node: TextureRect = karakter[nama]
					var logis: Vector2 = POSISI_PERPUSTAKAAN_TISHRI[nama]
					node.position = Vector2(logis.x - node.size.x * 0.5, logis.y - node.size.y)
					node.pivot_offset = Vector2(node.size.x * 0.5, node.size.y)
					node.scale = Vector2.ONE * SKALA_PERPUSTAKAAN_TISHRI
					node.flip_h = nama in ["ali", "seli", "ily"]
		elif daftar == ["av", "ali", "seli", "ily"] or daftar == ["av", "ily", "ali", "seli"]:
			_mulai_musik_ruang_av()
			_skala_dasar = SKALA_RUANG_AV
			for nama in POSISI_RUANG_AV:
				if karakter.has(nama) and daftar.has(nama):
					var node: TextureRect = karakter[nama]
					var logis: Vector2 = POSISI_RUANG_AV[nama]
					node.position = Vector2(logis.x - node.size.x * 0.5, logis.y - node.size.y)
					node.pivot_offset = Vector2(node.size.x * 0.5, node.size.y)
					node.scale = Vector2.ONE * SKALA_RUANG_AV
					node.flip_h = nama == "av"
			set_aura_av(true, 0.5)
		elif lineup_teras:
			for nama in POSISI_TERAS_TAMUS:
				var node: TextureRect = karakter[nama]
				node.position = POSISI_TERAS_TAMUS[nama]
				node.flip_h = nama == "tamus"
		elif lineup_kejar:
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
				node.flip_h = i > 0

	portal_effect.visible = show_portal
	aura_effect.visible = show_portal and tampil.has(karakter["tamus"])
	if show_portal:
		_mulai_musik_tegang()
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


func jalan_keluar_ruang_tamu(waktu_lanjut: float = -1.0) -> void:
	var anim := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim and anim.is_playing():
		anim.pause()
	_selesai = true
	dialogue_box.visible = false
	tutup_bicara()

	_hapus_tween_adegan()
	var durasi_maks := 0.0
	_tween_adegan = create_tween().set_parallel(true).set_trans(Tween.TRANS_LINEAR)
	for nama in TUJUAN_KELUAR_RUANG_TAMU:
		var node: TextureRect = karakter[nama]
		_ganti_pose(node, nama, "walk")
		node.flip_h = false
		node.scale = Vector2.ONE
		var durasi: float = DURASI_KELUAR_RUANG_TAMU[nama]
		durasi_maks = maxf(durasi_maks, durasi)
		_tween_adegan.tween_property(node, "position", TUJUAN_KELUAR_RUANG_TAMU[nama], durasi)
	_langkah_selama(durasi_maks - DURASI_FADE_KELUAR)
	fade_overlay.visible = true
	fade_overlay.color.a = 0.0
	_tween_adegan.tween_property(fade_overlay, "color:a", 1.0, DURASI_FADE_KELUAR).set_delay(durasi_maks - DURASI_FADE_KELUAR)
	await _tween_adegan.finished
	_tween_adegan = null
	_hentikan_langkah()
	if _sedang_pindah_scene:
		return

	for nama in TUJUAN_KELUAR_RUANG_TAMU:
		_ganti_pose(karakter[nama], nama, "idle")
	dialogue_box.visible = true
	if anim and waktu_lanjut > 0.0:
		anim.seek(waktu_lanjut - 0.05, true, true)
		anim.play()
	_selesai = false


func buka_teras_tamus(narasi: String = "", durasi_narasi: float = 3.9) -> void:
	_reset_efek()
	slide_image.visible = false
	cast_template.visible = true
	dialogue_box.visible = false

	for nama in ["ilo", "ily", "penjaga"]:
		karakter[nama].visible = false
	for nama in POSISI_MASUK_TERAS:
		var node: TextureRect = karakter[nama]
		node.position = POSISI_MASUK_TERAS[nama]
		node.flip_h = false
		node.visible = true
		_ganti_pose(node, nama, "walk")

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
	tamus.flip_h = true
	tamus.visible = false
	tamus.modulate = Color(1, 1, 1, 0.0)

	_tween_adegan = create_tween().set_parallel(true).set_trans(Tween.TRANS_LINEAR)
	for nama in POSISI_MASUK_TERAS:
		_tween_adegan.tween_property(karakter[nama], "position", POSISI_TERAS_TAMUS[nama], 1.1)
	_langkah_selama(1.1)
	await _tween_adegan.finished
	_tween_adegan = null
	_hentikan_langkah()
	if _sedang_pindah_scene:
		return
	for nama in POSISI_MASUK_TERAS:
		_ganti_pose(karakter[nama], nama, "idle")

	await get_tree().create_timer(0.2).timeout
	if _sedang_pindah_scene:
		return
	_mulai_musik_tegang()
	portal_effect.scale = Vector2(0.05, 0.05)
	portal_effect.modulate.a = 0.0
	portal_effect.visible = true
	_tween_adegan = create_tween().set_parallel(true)
	_tween_adegan.tween_property(portal_effect, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween_adegan.tween_property(portal_effect, "modulate:a", 1.0, 0.6)
	await _tween_adegan.finished
	_tween_adegan = null
	if _sedang_pindah_scene:
		return

	_putar_sfx(AUDIO_ENERGI, VOLUME_ENERGI_DB)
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
	if _sedang_pindah_scene:
		return

	for nama in ["ali", "raib", "seli"]:
		_ganti_pose(karakter[nama], nama, "combat")
		karakter[nama].flip_h = false
	dialogue_box.visible = true
	if narasi != "":
		tampilkan_teks(narasi, durasi_narasi)


func _reset_efek() -> void:
	_hapus_tween_adegan()
	if _tween_peta and _tween_peta.is_valid():
		_tween_peta.kill()
		_tween_peta = null
	if _tween_aura_av and _tween_aura_av.is_valid():
		_tween_aura_av.kill()
		_tween_aura_av = null
	_rute_generasi += 1
	_peta_audio_sudah_diputar = false
	_hentikan_langkah()
	_hentikan_energi()
	_hentikan_aura_av()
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
	aura_effect.modulate = Color(1, 1, 1, 0.6)
	aura_effect.visible = false
	bind_effect.visible = false
	capsule.visible = false
	flash_overlay.color.a = 0.0


func ikat_raib_energi_hijau(aktif: bool) -> void:
	if not cast_template.visible:
		return
	var raib: TextureRect = karakter["raib"]
	_ganti_pose(raib, "raib", "hurt" if aktif else "idle")
	raib.modulate = Color(0.72, 1.0, 0.82) if aktif else Color.WHITE
	bind_effect.visible = aktif
	if aktif:
		_mulai_musik_penculikan()
		_mulai_energi()
		bind_effect.texture = load(EFEK["ikat"])
		bind_effect.position = raib.position
		bind_effect.size = raib.size
	else:
		_hentikan_energi()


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

	_mulai_musik_penculikan()
	_putar_sfx(AUDIO_WHOOSH, -4.0)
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
	_tween_adegan.finished.connect(_hentikan_energi, CONNECT_ONE_SHOT)


func kejar_dan_tutup_portal(durasi_kejar: float = 0.9, durasi_tutup: float = 0.4) -> void:
	if not cast_template.visible:
		return
	var anim := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim and anim.is_playing():
		anim.pause()
	_selesai = true
	_hentikan_energi()
	_mulai_musik_kejar()

	_hapus_tween_adegan()
	_tween_adegan = create_tween()
	var mulai := true
	var tujuan := {"ali": POSISI_LARI_ALI, "seli": POSISI_LARI_SELI}
	for nama in DAFTAR_KEJAR:
		var node: TextureRect = karakter[nama]
		if not node.visible:
			continue
		_ganti_pose(node, nama, "run")
		node.flip_h = false
		if mulai:
			_tween_adegan.tween_property(node, "position", tujuan[nama], durasi_kejar)
			mulai = false
		else:
			_tween_adegan.parallel().tween_property(node, "position", tujuan[nama], durasi_kejar)
	_lari_selama(durasi_kejar, 0.22)

	_siap_pivot(portal_effect)
	_tween_adegan.tween_callback(_nyalakan_flash)
	_tween_adegan.tween_property(portal_effect, "scale", Vector2.ZERO, durasi_tutup)
	_tween_adegan.parallel().tween_property(flash_overlay, "color:a", 0.0, durasi_tutup)
	await _tween_adegan.finished
	_tween_adegan = null
	_hentikan_langkah()
	if _sedang_pindah_scene:
		return
	portal_effect.scale = Vector2.ZERO
	portal_effect.visible = false

	bicara("seli", "Portalnya hilang... Raib sudah dibawa pergi.", 1.65)
	await _tunggu_dialog()
	if _sedang_pindah_scene:
		return
	bicara("ali", "Kita harus kembali ke rumah Ilo. Kita butuh bantuannya.", 1.8)
	await _tunggu_dialog()
	if _sedang_pindah_scene:
		return
	tutup_bicara()

	_tween_adegan = create_tween()
	_tween_adegan.tween_property(fade_overlay, "color:a", 1.0, 0.9)
	await _tween_adegan.finished
	_tween_adegan = null
	if _sedang_pindah_scene:
		return
	if next_scene_path != "" and ResourceLoader.exists(next_scene_path):
		_sedang_pindah_scene = true
		_perbarui_hud()
		_hentikan_semua_musik()
		_hentikan_blip()
		get_tree().call_deferred("change_scene_to_file", next_scene_path)


func adegan_kapsul_tishri(narasi: String = "", durasi_narasi: float = 4.0) -> void:
	if not cast_template.visible:
		return
	var anim := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim and anim.is_playing():
		anim.pause()
	_selesai = true
	_reset_efek()
	_mulai_musik_kapsul()
	slide_image.visible = false
	cast_template.visible = true
	dialogue_box.visible = false
	bubble.visible = false

	for nama in karakter:
		karakter[nama].visible = nama in DAFTAR_KAPSUL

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
		node.flip_h = false
		node.z_index = 0
		node.modulate = Color.WHITE
		node.visible = true
		_ganti_pose(node, nama, "idle")

	fade_overlay.visible = true
	fade_overlay.color.a = 1.0
	_tween_adegan = create_tween()
	_tween_adegan.tween_property(fade_overlay, "color:a", 0.0, 0.9)
	await _tween_adegan.finished
	_tween_adegan = null
	if _sedang_pindah_scene:
		return

	dialogue_box.visible = true
	if narasi != "":
		tampilkan_teks(narasi, durasi_narasi)
	for nama in DAFTAR_KAPSUL:
		_ganti_pose(karakter[nama], nama, "walk")
	_tween_adegan = create_tween().set_parallel(true).set_trans(Tween.TRANS_LINEAR)
	for nama in DAFTAR_KAPSUL:
		_tween_adegan.tween_property(karakter[nama], "position", POSISI_DEKAT_KAPSUL[nama], 1.6)
	_langkah_selama(1.6)
	await _tween_adegan.finished
	_tween_adegan = null
	_hentikan_langkah()
	if _sedang_pindah_scene:
		return
	for nama in DAFTAR_KAPSUL:
		_ganti_pose(karakter[nama], nama, "idle")

	await _tunggu_dialog()
	if _sedang_pindah_scene:
		return

	dialogue_box.visible = false
	for nama in DAFTAR_KAPSUL:
		var node: TextureRect = karakter[nama]
		node.z_index = 1
		_ganti_pose(node, nama, "walk")
	_tween_adegan = create_tween().set_parallel(true).set_trans(Tween.TRANS_LINEAR)
	for nama in DAFTAR_KAPSUL:
		var node: TextureRect = karakter[nama]
		_tween_adegan.tween_property(node, "position", KAPSUL_PINTU - node.size * 0.5, 0.6)
	_langkah_selama(0.6)
	await _tween_adegan.finished
	_tween_adegan = null
	_hentikan_langkah()
	if _sedang_pindah_scene:
		return
	for nama in DAFTAR_KAPSUL:
		var node: TextureRect = karakter[nama]
		node.visible = false
		node.z_index = 0
		node.modulate = Color.WHITE

	_tween_adegan = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween_adegan.tween_property(capsule, "position", KAPSUL_HOVER - capsule.size * 0.5, 0.4)
	await _tween_adegan.finished
	_tween_adegan = null
	if _sedang_pindah_scene:
		return

	_putar_sfx(AUDIO_WHOOSH, -2.0)
	capsule.texture = load(FOLDER_KAPSUL + "capsule_up-right.png")
	_tween_adegan = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween_adegan.tween_property(capsule, "position", KAPSUL_TERBANG - capsule.size * 0.5, 1.3)
	await _tween_adegan.finished
	_tween_adegan = null
	if _sedang_pindah_scene:
		return
	capsule.visible = false

	_tween_adegan = create_tween()
	_tween_adegan.tween_property(fade_overlay, "color:a", 1.0, 0.9)
	await _tween_adegan.finished
	_tween_adegan = null
	if _sedang_pindah_scene:
		return
	if next_scene_path != "" and ResourceLoader.exists(next_scene_path):
		_sedang_pindah_scene = true
		_perbarui_hud()
		_hentikan_semua_musik()
		_hentikan_blip()
		get_tree().call_deferred("change_scene_to_file", next_scene_path)


func siapkan_ruang_tamu_bantuan(pose: String = "idle") -> void:
	slide_image.visible = false
	cast_template.visible = true
	_reset_efek()
	_mulai_musik_bantuan()
	for nama in karakter:
		var node: TextureRect = karakter[nama]
		node.visible = POSISI_BANTUAN_ILO.has(nama)
		node.scale = Vector2.ONE
	for nama in POSISI_BANTUAN_ILO:
		var node: TextureRect = karakter[nama]
		node.position = POSISI_BANTUAN_ILO[nama]
		node.flip_h = nama in ["ali", "seli"]
		_ganti_pose(node, nama, pose)
		node.pivot_offset = Vector2(node.size.x * 0.5, node.size.y)


func berangkat_ke_garasi_kapsul() -> void:
	var anim := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim and anim.is_playing():
		anim.pause()
	_selesai = true
	_hapus_tween_adegan()
	_hentikan_ketik_narasi()
	inset_image.modulate.a = 0.0
	dialogue_box.visible = false
	tutup_bicara()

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
		node.pivot_offset = Vector2(node.size.x * 0.5, node.size.y)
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

	_tween_adegan = create_tween().set_parallel(true)
	_tween_adegan.tween_method(geser_ily, 0.0, 1.0, 0.9)
	_tween_adegan.tween_property(karakter["ali"], "position", posisi_mulut["ali"], 0.9)
	_tween_adegan.tween_property(karakter["seli"], "position", posisi_mulut["seli"], 0.9)
	_langkah_selama(1.9)
	await _tween_adegan.finished
	_tween_adegan = null
	if _sedang_pindah_scene:
		return

	for nama in daftar:
		karakter[nama].flip_h = true
	_tween_adegan = create_tween().set_parallel(true)
	for nama in daftar:
		var node: TextureRect = karakter[nama]
		_tween_adegan.tween_property(node, "position", posisi_akhir[nama], 1.0)
		_tween_adegan.tween_property(node, "scale", Vector2(0.78, 0.78), 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_tween_adegan.tween_property(node, "modulate:a", 0.0, 0.5).set_delay(0.5)
	await _tween_adegan.finished
	_tween_adegan = null
	_hentikan_langkah()
	if _sedang_pindah_scene:
		return
	for nama in daftar:
		karakter[nama].visible = false

	fade_overlay.visible = true
	fade_overlay.color.a = 0.0
	_tween_adegan = create_tween()
	_tween_adegan.tween_property(fade_overlay, "color:a", 1.0, 0.9)
	await _tween_adegan.finished
	_tween_adegan = null
	if _sedang_pindah_scene:
		return
	for nama in daftar:
		var node: TextureRect = karakter[nama]
		node.scale = Vector2.ONE
		node.modulate = Color.WHITE
	if next_scene_path != "" and ResourceLoader.exists(next_scene_path):
		_sedang_pindah_scene = true
		_perbarui_hud()
		_hentikan_semua_musik()
		_hentikan_blip()
		get_tree().call_deferred("change_scene_to_file", next_scene_path)


func masuk_lorong_perpustakaan() -> void:
	var anim := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim and anim.is_playing():
		anim.pause()
	_selesai = true
	_menunggu_dialog = false
	_hapus_tween_adegan()
	_hentikan_ketik_narasi()
	dialogue_box.visible = false
	tutup_bicara()
	_mulai_musik_perpustakaan()

	karakter["ily"].get_parent().y_sort_enabled = true
	for nama in DAFTAR_LORONG_PERPUSTAKAAN:
		var node: TextureRect = karakter[nama]
		node.visible = true
		node.scale = Vector2.ONE * SKALA_PERPUSTAKAAN_TISHRI
		node.modulate = Color.WHITE
		_ganti_pose(node, nama, "idle")
		node.flip_h = true
		node.pivot_offset = Vector2(node.size.x * 0.5, node.size.y)
		var awal: Vector2 = POSISI_PERPUSTAKAAN_TISHRI[nama]
		node.position = Vector2(awal.x - node.size.x * 0.5, awal.y - node.size.y)

	for nama in DAFTAR_LORONG_PERPUSTAKAAN:
		_ganti_pose(karakter[nama], nama, "walk")
	_tween_adegan = create_tween().set_parallel(true).set_trans(Tween.TRANS_LINEAR)
	for nama in DAFTAR_LORONG_PERPUSTAKAAN:
		var node: TextureRect = karakter[nama]
		var tujuan: Vector2 = TUJUAN_LORONG_PERPUS_TAHAP_1[nama]
		_tween_adegan.tween_property(node, "position", Vector2(tujuan.x - node.size.x * 0.5, tujuan.y - node.size.y), 1.6)
	_langkah_selama(2.6)
	await _tween_adegan.finished
	_tween_adegan = null
	if _sedang_pindah_scene:
		return

	_tween_adegan = create_tween().set_parallel(true).set_trans(Tween.TRANS_LINEAR)
	for nama in DAFTAR_LORONG_PERPUSTAKAAN:
		var node: TextureRect = karakter[nama]
		var tujuan: Vector2 = TUJUAN_LORONG_PERPUS_TAHAP_2[nama]
		_tween_adegan.tween_property(node, "position", Vector2(tujuan.x - node.size.x * 0.5, tujuan.y - node.size.y), 1.0)
		_tween_adegan.tween_property(node, "scale", Vector2.ONE * 0.8 * SKALA_PERPUSTAKAAN_TISHRI, 1.0)
		_tween_adegan.tween_property(node, "modulate:a", 0.0, 1.0)
	await _tween_adegan.finished
	_tween_adegan = null
	_hentikan_langkah()
	if _sedang_pindah_scene:
		return

	for nama in DAFTAR_LORONG_PERPUSTAKAAN:
		var node: TextureRect = karakter[nama]
		node.visible = false
		node.scale = Vector2.ONE * SKALA_PERPUSTAKAAN_TISHRI
		node.modulate = Color.WHITE

	fade_overlay.visible = true
	fade_overlay.color.a = 0.0
	_tween_adegan = create_tween()
	_tween_adegan.tween_property(fade_overlay, "color:a", 1.0, 0.9)
	await _tween_adegan.finished
	_tween_adegan = null
	if _sedang_pindah_scene:
		return
	for nama in DAFTAR_LORONG_PERPUSTAKAAN:
		karakter[nama].scale = Vector2.ONE * SKALA_PERPUSTAKAAN_TISHRI
		karakter[nama].modulate.a = 1.0
	penjaga_perpus_clip.clip_contents = false
	if next_scene_path != "" and ResourceLoader.exists(next_scene_path):
		_sedang_pindah_scene = true
		_perbarui_hud()
		_hentikan_semua_musik()
		_hentikan_blip()
		get_tree().call_deferred("change_scene_to_file", next_scene_path)


func set_aura_av(aktif: bool, durasi_fade: float = 0.4) -> void:
	if _tween_aura_av and _tween_aura_av.is_valid():
		_tween_aura_av.kill()
		_tween_aura_av = null
	var av: TextureRect = karakter.get("av")
	if not aktif:
		_hentikan_aura_av()
		if not aura_effect.visible:
			return
		_tween_aura_av = create_tween()
		_tween_aura_av.tween_property(aura_effect, "modulate:a", 0.0, maxf(0.05, durasi_fade))
		_tween_aura_av.tween_callback(func() -> void: aura_effect.visible = false)
		return
	if av == null or not av.visible:
		return
	var tex: Texture2D = load(EFEK["matahari"])
	aura_effect.texture = tex
	aura_effect.size = tex.get_size() * 1.15
	var pusat_av := av.position + Vector2(av.size.x * 0.5, av.size.y) - Vector2(0, av.size.y * 0.5 * av.scale.y)
	aura_effect.position = pusat_av - aura_effect.size * 0.5
	aura_effect.z_index = maxi(0, av.z_index - 1)
	aura_effect.modulate = Color(1.0, 1.0, 1.0, 0.0)
	aura_effect.visible = true
	_mulai_aura_av()
	_tween_aura_av = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween_aura_av.tween_property(aura_effect, "modulate", Color(1.0, 1.0, 1.0, 0.55), maxf(0.05, durasi_fade))


func masuk_slide_peta_petualangan(putar_sfx_kertas: bool = true, jumlah_titik: int = 3, jeda_titik: float = 0.35) -> void:
	_cache_audio.erase(musik_peta_petualangan_path)
	_cache_audio.erase(AUDIO_BUKA_PETA)
	_musik_peta_petualangan_mulai = false
	_mulai_musik_peta_petualangan(true)
	if putar_sfx_kertas and not _peta_audio_sudah_diputar:
		_peta_audio_sudah_diputar = true
		_putar_audio_paksa(AUDIO_BUKA_PETA, -4.0, false)
	inset_image.visible = true
	inset_image.modulate.a = 0.9
	await tampilkan_rute_peta(jumlah_titik, jeda_titik, 0.2)


func debug_tes_audio_9() -> void:
	_cache_audio.erase(musik_peta_petualangan_path)
	_cache_audio.erase(AUDIO_BUKA_PETA)
	print("cek 9:", musik_peta_petualangan_path, " exists=", ResourceLoader.exists(musik_peta_petualangan_path))
	print("cek peta:", AUDIO_BUKA_PETA, " exists=", ResourceLoader.exists(AUDIO_BUKA_PETA))
	_putar_audio_paksa(AUDIO_BUKA_PETA, -2.0, false)
	_putar_audio_paksa(musik_peta_petualangan_path, -6.0, true)
	masuk_slide_peta_petualangan(true, 3, 0.35)


func _putar_audio_paksa(path: String, volume_db: float = 0.0, loop_aktif: bool = false) -> void:
	if path == "" or _darurat_player == null:
		return
	if not ResourceLoader.exists(path):
		push_warning("Cutscene AUDIO paksa: file tidak ada '%s'" % path)
		return
	var stream := load(path) as AudioStream
	if stream == null:
		push_warning("Cutscene AUDIO paksa: gagal load stream '%s'" % path)
		return
	if loop_aktif:
		_aktifkan_loop(stream)
	_darurat_player.stop()
	_darurat_player.stream = stream
	_darurat_player.volume_db = volume_db
	_darurat_player.pitch_scale = 1.0
	_darurat_player.play()


func buka_peta_matahari(aktif: bool) -> void:
	if not cast_template.visible:
		return
	if _tween_peta and _tween_peta.is_valid():
		_tween_peta.kill()
		_tween_peta = null
	if not aktif:
		_rute_generasi += 1
		_peta_audio_sudah_diputar = false
		inset_image.modulate.a = 0.0
		set_aura_av(false, 0.25)
		return
	inset_image.visible = true
	inset_image.modulate.a = 0.9
	set_aura_av(true, 0.25)


func tampilkan_peta_kuno(durasi_fade: float = 0.45, jumlah_titik: int = 3, jeda_titik: float = 0.35) -> void:
	if not cast_template.visible:
		return
	if _tween_peta and _tween_peta.is_valid():
		_tween_peta.kill()
		_tween_peta = null
	inset_image.visible = true
	inset_image.modulate.a = 0.0
	if not _peta_audio_sudah_diputar:
		_peta_audio_sudah_diputar = true
		_putar_audio_paksa(AUDIO_BUKA_PETA, -4.0, false)
	_tween_peta = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween_peta.tween_property(inset_image, "modulate:a", 0.9, maxf(0.05, durasi_fade))
	await _tween_peta.finished
	_tween_peta = null
	set_aura_av(true, 0.3)
	await tampilkan_rute_peta(jumlah_titik, jeda_titik, 0.25)


func bunyi_penanda_peta(pitch: float = 1.0) -> void:
	_putar_sfx_pitch(AUDIO_PENANDA_PETA, -6.0, pitch)


func tampilkan_rute_peta(jumlah_titik: int = 3, jeda: float = 0.35, jeda_awal: float = 0.0) -> void:
	_rute_generasi += 1
	var gen := _rute_generasi
	_mulai_musik_peta_petualangan()
	if jeda_awal > 0.0:
		await get_tree().create_timer(jeda_awal).timeout
		if not is_inside_tree() or gen != _rute_generasi:
			return
	for i in maxi(1, jumlah_titik):
		bunyi_penanda_peta(1.0 + i * 0.06)
		if i < jumlah_titik - 1:
			await get_tree().create_timer(jeda).timeout
			if not is_inside_tree() or gen != _rute_generasi:
				return


func _tunggu_dialog() -> void:
	_menunggu_dialog = true
	_konfirmasi_dialog = false
	_mulai_cooldown_input()
	_perbarui_skip_hint()
	while is_inside_tree() and not _konfirmasi_dialog and not _sedang_pindah_scene:
		if not _pref_manual and not _narasi_sedang_diketik and not _bubble_sedang_diketik:
			break
		await get_tree().process_frame
	_menunggu_dialog = false
	_konfirmasi_dialog = false
	_perbarui_skip_hint()


func _tunggu_auto_narasi(anim: AnimationPlayer) -> void:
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
	if is_instance_valid(anim) and not _sedang_pindah_scene:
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
	if is_instance_valid(anim) and not _sedang_pindah_scene:
		anim.play()


func _lanjutkan_timeline_otomatis() -> void:
	_auto_narasi_menunggu = false
	_auto_bubble_menunggu = false
	_menunggu_manual = false
	_perbarui_skip_hint()
	var anim := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim and not anim.is_playing() and not _sedang_pindah_scene:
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
	_hentikan_blip()
	_perbarui_skip_hint()


func _mulai_cooldown_input() -> void:
	_cooldown_input = COOLDOWN_INPUT


func _hentikan_ketik_narasi() -> void:
	if _tween_teks and _tween_teks.is_valid():
		_tween_teks.kill()
	_tween_teks = null
	_narasi_sedang_diketik = false
	if not _bubble_sedang_diketik:
		_hentikan_blip()
	_perbarui_skip_hint()


func _selesai_ketik_narasi() -> void:
	_narasi_sedang_diketik = false
	_tween_teks = null
	if not _bubble_sedang_diketik:
		_hentikan_blip()
	_mulai_cooldown_input()
	_perbarui_skip_hint()


func _selesaikan_ketik_bubble() -> void:
	if _tween_bubble_teks and _tween_bubble_teks.is_valid():
		_tween_bubble_teks.kill()
	_tween_bubble_teks = null
	_bubble_sedang_diketik = false
	bubble.modulate.a = 1.0
	bubble_teks.visible_ratio = 1.0
	if not _narasi_sedang_diketik:
		_hentikan_blip()
	_mulai_cooldown_input()
	_perbarui_skip_hint()


func _nyalakan_flash() -> void:
	_putar_sfx(AUDIO_PORTAL_TUTUP, -4.0)
	flash_overlay.color.a = 220.0 / 255.0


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


func bicara(nama: String, teks: String, _durasi_ketik: float = -1.0) -> void:
	_hentikan_langkah()
	_auto_bubble_menunggu = false
	if _tween_bubble_teks and _tween_bubble_teks.is_valid():
		_tween_bubble_teks.kill()
	_tween_bubble_teks = null
	_bubble_sedang_diketik = false
	var kunci := nama.to_lower()
	_nada_bubble = float(NADA_SUARA.get(kunci, 1.0))
	_blip_bubble_terakhir = 0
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
	_tween_bubble_teks.tween_callback(_selesaikan_ketik_bubble)
	var anim := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if _pref_manual and anim and anim.is_playing() and not _menunggu_dialog and not _sedang_pindah_scene:
		_auto_bubble_menunggu = true
		anim.pause()
		_tunggu_auto_bubble(anim)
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
	if not _narasi_sedang_diketik:
		_hentikan_blip()
	if _tween_bicara:
		_tween_bicara.kill()
		_tween_bicara = null
	for node in karakter.values():
		node.scale = Vector2.ONE * _skala_dasar
	_perbarui_skip_hint()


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
	return _scan_folder(folder, [prefix, String(data["idle"])])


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
	var skip: bool = (
		event.is_action_pressed("ui_cancel") or
		(event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE)
	)
	if skip:
		get_viewport().set_input_as_handled()
		_lewati_scene()
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _hud and _hud.get_global_rect().has_point(event.position):
			return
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
	if _sedang_pindah_scene:
		return
	if _pref_manual and _menunggu_manual:
		return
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
			if _bubble_sedang_diketik:
				_selesaikan_ketik_bubble()
				return
		elif _narasi_sedang_diketik:
			_hentikan_ketik_narasi()
			narrative_text.visible_ratio = 1.0
			_mulai_cooldown_input()
			return
		_konfirmasi_dialog = true
		dialog_dikonfirmasi.emit()
		return
	if _sedang_pindah_scene:
		return
	if bubble.visible and _bubble_sedang_diketik:
		_selesaikan_ketik_bubble()
		return
	if _narasi_sedang_diketik:
		_hentikan_ketik_narasi()
		narrative_text.visible_ratio = 1.0
		_mulai_cooldown_input()
		return
	if _auto_narasi_menunggu or _auto_bubble_menunggu:
		if _menunggu_manual or _pref_manual:
			_lanjutkan_timeline_otomatis()
		return


func _siapkan_audio() -> void:
	_musik_a = AudioStreamPlayer.new()
	_musik_b = AudioStreamPlayer.new()
	_darurat_player = AudioStreamPlayer.new()
	add_child(_musik_a)
	add_child(_musik_b)
	add_child(_darurat_player)
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_sfx_pool.append(p)
	for i in 3:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_blip_pool.append(p)
	_langkah_player = AudioStreamPlayer.new()
	add_child(_langkah_player)
	_energi_player = AudioStreamPlayer.new()
	add_child(_energi_player)
	_aura_av_player = AudioStreamPlayer.new()
	add_child(_aura_av_player)

	if musik_awal_path == "":
		push_warning("Cutscene AUDIO: musik_awal_path kosong di '%s'" % name)
	else:
		var musik := _muat_audio(musik_awal_path)
		if musik != null:
			_aktifkan_loop(musik)
			_musik_a.stream = musik
			_musik_a.volume_db = VOLUME_MUSIK_AWAL_DB
			_musik_a.pitch_scale = 1.0
			_musik_a.play()
			_musik_aktif_slot = "a"
			_musik_terakhir_path = musik_awal_path


func _hentikan_semua_musik() -> void:
	if _tween_musik and _tween_musik.is_valid():
		_tween_musik.kill()
	if _musik_a and _musik_a.playing:
		_musik_a.stop()
	if _musik_b and _musik_b.playing:
		_musik_b.stop()
	if _darurat_player and _darurat_player.playing:
		_darurat_player.stop()


func _hentikan_blip() -> void:
	for p in _blip_pool:
		if p and p.playing:
			p.stop()


func _hentikan_langkah() -> void:
	_langkah_generasi += 1
	if _langkah_player and _langkah_player.playing:
		_langkah_player.stop()


func _mulai_energi() -> void:
	var stream := _muat_audio(AUDIO_ENERGI)
	if stream == null or _energi_player == null:
		return
	_aktifkan_loop(stream)
	if _energi_player.stream == stream and _energi_player.playing:
		return
	_energi_player.stream = stream
	_energi_player.volume_db = VOLUME_ENERGI_DB + OFFSET_SFX_DB
	_energi_player.play()


func _hentikan_energi() -> void:
	if _energi_player and _energi_player.playing:
		_energi_player.stop()


func _mulai_aura_av() -> void:
	if audio_aura_av_path == "" or _aura_av_player == null:
		return
	var stream := _muat_audio(audio_aura_av_path)
	if stream == null:
		return
	_aktifkan_loop(stream)
	if _aura_av_player.stream == stream and _aura_av_player.playing:
		return
	_aura_av_player.stream = stream
	_aura_av_player.volume_db = VOLUME_AURA_AV_DB + OFFSET_SFX_DB
	_aura_av_player.play()


func _hentikan_aura_av() -> void:
	if _aura_av_player and _aura_av_player.playing:
		_aura_av_player.stop()


func _muat_audio(path: String) -> AudioStream:
	if path == "":
		return null
	if _cache_audio.has(path):
		var cached: Variant = _cache_audio[path]
		if cached is AudioStream:
			return cached
	var stream: AudioStream = null
	if ResourceLoader.exists(path):
		stream = load(path) as AudioStream
		if stream != null:
			_cache_audio[path] = stream
		else:
			push_warning("Cutscene AUDIO: gagal memuat stream '%s'" % path)
	else:
		push_warning("Cutscene AUDIO: file tidak ditemukan '%s'" % path)
	return stream


func _aktifkan_loop(stream: AudioStream) -> void:
	if stream is AudioStreamMP3 or stream is AudioStreamOggVorbis:
		stream.set("loop", true)
	elif stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD


func _crossfade_musik(path: String, target_db: float, pitch: float = 1.0) -> bool:
	var musik := _muat_audio(path)
	if musik == null:
		return false
	_aktifkan_loop(musik)

	var aktif := _musik_a if _musik_aktif_slot == "a" else _musik_b
	var tujuan := _musik_b if _musik_aktif_slot == "a" else _musik_a
	if aktif.stream == musik and aktif.playing and is_equal_approx(aktif.pitch_scale, pitch):
		_musik_terakhir_path = path
		return true

	tujuan.stop()
	tujuan.stream = musik
	tujuan.pitch_scale = pitch
	tujuan.volume_db = -60.0
	tujuan.play()

	if _tween_musik and _tween_musik.is_valid():
		_tween_musik.kill()
	_tween_musik = create_tween().set_parallel(true)
	_tween_musik.tween_property(tujuan, "volume_db", target_db, DURASI_CROSSFADE_MUSIK)
	if aktif.playing:
		_tween_musik.tween_property(aktif, "volume_db", -60.0, DURASI_CROSSFADE_MUSIK)
		_tween_musik.chain().tween_callback(aktif.stop)

	_musik_aktif_slot = "b" if _musik_aktif_slot == "a" else "a"
	_musik_terakhir_path = path
	return true


func _reset_flag_musik() -> void:
	_musik_tegang_mulai = false
	_musik_penculikan_mulai = false
	_musik_kejar_mulai = false
	_musik_bantuan_mulai = false
	_musik_kapsul_mulai = false
	_musik_perpustakaan_mulai = false
	_musik_ruang_av_mulai = false
	_musik_peta_petualangan_mulai = false


func slide_musik_track(path_atau_key: String, volume_db: float = VOLUME_MUSIK_TEGANG_DB, pitch: float = 1.0) -> void:
	var target := path_atau_key
	if MUSIK_SLIDE.has(path_atau_key):
		target = String(MUSIK_SLIDE[path_atau_key])
	elif MUSIK_FUNGSI.has(path_atau_key):
		target = String(MUSIK_FUNGSI[path_atau_key])
	if target == "" or target == _musik_terakhir_path:
		return
	if _crossfade_musik(target, volume_db, pitch):
		_reset_flag_musik()


func _putar_musik_untuk_slide(image_path: String) -> void:
	if image_path == "":
		return
	var lower := image_path.to_lower()
	for key in MUSIK_SLIDE:
		if lower.contains(String(key).to_lower()):
			var path := String(MUSIK_SLIDE[key])
			if path != "" and path != _musik_terakhir_path:
				if _crossfade_musik(path, VOLUME_MUSIK_TEGANG_DB, 1.0):
					_reset_flag_musik()
			return


func _mulai_musik_awal() -> void:
	_reset_flag_musik()
	_crossfade_musik(musik_awal_path, VOLUME_MUSIK_AWAL_DB, 1.0)


func _mulai_musik_tegang() -> void:
	if _musik_tegang_mulai or _musik_penculikan_mulai or _musik_kejar_mulai or _musik_kapsul_mulai or _musik_perpustakaan_mulai or _musik_ruang_av_mulai or _musik_peta_petualangan_mulai:
		return
	if _crossfade_musik(musik_tegang_path, VOLUME_MUSIK_TEGANG_DB, 1.0):
		_musik_tegang_mulai = true


func mulai_musik_penculikan() -> void:
	_mulai_musik_penculikan()


func _mulai_musik_penculikan() -> void:
	if _musik_penculikan_mulai:
		return
	var path := musik_penculikan_path if musik_penculikan_path != "" else musik_tegang_path
	if _crossfade_musik(path, VOLUME_MUSIK_PENCULIKAN_DB, 1.0):
		_reset_flag_musik()
		_musik_penculikan_mulai = true


func mulai_musik_kejar() -> void:
	_mulai_musik_kejar()


func _mulai_musik_kejar() -> void:
	if _musik_kejar_mulai:
		return
	if musik_kejar_path != "":
		if _crossfade_musik(musik_kejar_path, VOLUME_MUSIK_KEJAR_DB, 1.0):
			_reset_flag_musik()
			_musik_kejar_mulai = true
		return
	if musik_tegang_path != "" and _crossfade_musik(musik_tegang_path, VOLUME_MUSIK_KEJAR_DB, PITCH_MUSIK_KEJAR_FALLBACK):
		_reset_flag_musik()
		_musik_kejar_mulai = true


func mulai_musik_bantuan() -> void:
	_mulai_musik_bantuan()


func _mulai_musik_bantuan() -> void:
	if _musik_bantuan_mulai:
		return
	var path := String(MUSIK_FUNGSI.get("ruang_tamu_bantuan", ""))
	if path == "":
		path = musik_kejar_path
	if path == "":
		path = musik_awal_path
	if _crossfade_musik(path, VOLUME_MUSIK_BANTUAN_DB, 1.0):
		_reset_flag_musik()
		_musik_bantuan_mulai = true


func mulai_musik_kapsul() -> void:
	_mulai_musik_kapsul()


func _mulai_musik_kapsul() -> void:
	if _musik_kapsul_mulai:
		return
	var path := String(MUSIK_FUNGSI.get("kapsul", ""))
	if path == "":
		path = musik_kapsul_path
	if path == "":
		return
	if _crossfade_musik(path, VOLUME_MUSIK_KAPSUL_DB, 1.0):
		_reset_flag_musik()
		_musik_kapsul_mulai = true


func mulai_musik_perpustakaan() -> void:
	_mulai_musik_perpustakaan()


func _mulai_musik_perpustakaan() -> void:
	if _musik_perpustakaan_mulai:
		return
	var path := String(MUSIK_FUNGSI.get("perpustakaan", ""))
	if path == "":
		path = musik_perpustakaan_path
	if path == "":
		path = musik_kapsul_path
	if path == "":
		path = musik_awal_path
	if _crossfade_musik(path, VOLUME_MUSIK_PERPUSTAKAAN_DB, 1.0):
		_reset_flag_musik()
		_musik_perpustakaan_mulai = true


func mulai_musik_ruang_av() -> void:
	_mulai_musik_ruang_av()


func _mulai_musik_ruang_av() -> void:
	if _musik_ruang_av_mulai:
		return
	var path := String(MUSIK_FUNGSI.get("ruang_av", ""))
	if path == "":
		path = musik_ruang_av_path
	if path == "":
		path = musik_perpustakaan_path
	if path == "":
		path = musik_awal_path
	if _crossfade_musik(path, VOLUME_MUSIK_RUANG_AV_DB, 1.0):
		_reset_flag_musik()
		_musik_ruang_av_mulai = true


func mulai_musik_peta_petualangan() -> void:
	_mulai_musik_peta_petualangan(true)


func _mulai_musik_peta_petualangan(paksa_ganti: bool = false) -> void:
	if _musik_peta_petualangan_mulai and not paksa_ganti:
		return
	var path := musik_peta_petualangan_path
	if path == "":
		path = String(MUSIK_FUNGSI.get("peta_petualangan", ""))
	if path == "":
		path = musik_kapsul_path
	if path == "":
		return
	if paksa_ganti:
		_musik_terakhir_path = ""
	if not _crossfade_musik(path, VOLUME_MUSIK_PETA_PETUALANGAN_DB, 1.0):
		_putar_audio_paksa(path, VOLUME_MUSIK_PETA_PETUALANGAN_DB, true)
	_reset_flag_musik()
	_musik_peta_petualangan_mulai = true


func _putar_sfx(path: String, volume_db: float = 0.0, variasi_nada: float = 0.0) -> void:
	_putar_sfx_pitch(path, volume_db, 1.0 + randf_range(-variasi_nada, variasi_nada))


func _putar_sfx_pitch(path: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	var stream := _muat_audio(path)
	if stream == null or _sfx_pool.is_empty():
		return
	var p := _sfx_pool[_sfx_indeks]
	_sfx_indeks = (_sfx_indeks + 1) % _sfx_pool.size()
	p.stream = stream
	p.volume_db = volume_db + OFFSET_SFX_DB
	p.pitch_scale = pitch
	p.play()


func _langkah_selama(durasi: float, jeda: float = 0.34, path_sfx: String = AUDIO_LANGKAH, pitch_dasar: float = 1.0) -> void:
	_hentikan_langkah()
	var stream := _muat_audio(path_sfx)
	if stream == null or _langkah_player == null or durasi <= 0.0:
		return
	var gen := _langkah_generasi
	var waktu := ElapsedTimer.new(durasi)
	while waktu.sisa > 0.0 and is_inside_tree() and gen == _langkah_generasi:
		if _langkah_player.playing:
			_langkah_player.stop()
		_langkah_player.stream = stream
		_langkah_player.volume_db = -8.0 + OFFSET_SFX_DB
		_langkah_player.pitch_scale = pitch_dasar + randf_range(-0.1, 0.1)
		_langkah_player.play()
		var speed := maxf(0.25, _kecepatan_efektif())
		var step := minf(jeda / speed, waktu.sisa)
		await get_tree().create_timer(step).timeout
		waktu.sisa -= step
	if gen == _langkah_generasi:
		_hentikan_langkah()


func _lari_selama(durasi: float, jeda: float = 0.22) -> void:
	await _langkah_selama(durasi, jeda, AUDIO_LARI, 1.24)


class ElapsedTimer:
	var sisa: float
	func _init(p_sisa: float) -> void:
		sisa = p_sisa


func _putar_blip(nada: float) -> void:
	var stream := _muat_audio(AUDIO_BLIP)
	if stream == null or _blip_pool.is_empty():
		return
	var p := _blip_pool[_blip_indeks]
	_blip_indeks = (_blip_indeks + 1) % _blip_pool.size()
	p.stream = stream
	p.volume_db = VOLUME_BLIP_DB
	p.pitch_scale = nada + randf_range(-0.04, 0.04)
	p.play()


func _perbarui_blip_teks() -> void:
	if _narasi_sedang_diketik and narrative_text.visible and narrative_text.visible_ratio < 0.999:
		var teks := narrative_text.get_parsed_text()
		var jumlah := int(narrative_text.visible_ratio * narrative_text.get_total_character_count())
		if jumlah - _blip_narasi_terakhir >= BLIP_SETIAP:
			_blip_narasi_terakhir = jumlah
			if jumlah > 0 and jumlah <= teks.length() and teks[jumlah - 1] != " ":
				_putar_blip(NADA_NARASI)
	if _bubble_sedang_diketik and bubble.visible and bubble_teks.visible_ratio < 0.999:
		var teks_b := bubble_teks.get_parsed_text()
		var jumlah_b := int(bubble_teks.visible_ratio * bubble_teks.get_total_character_count())
		if jumlah_b - _blip_bubble_terakhir >= BLIP_SETIAP:
			_blip_bubble_terakhir = jumlah_b
			if jumlah_b > 0 and jumlah_b <= teks_b.length() and teks_b[jumlah_b - 1] != " ":
				_putar_blip(_nada_bubble)
