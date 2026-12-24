extends CanvasLayer

signal dialog_dikonfirmasi

@export_file("*.tscn") var next_scene_path: String = ""
@export_file("*.png", "*.jpg", "*.jpeg") var background_path: String = ""
@export var anim_name: String = "play_cutscene"
@export var bisa_di_skip: bool = true
# Matikan untuk mengatur posisi & flip_h karakter sendiri lewat drag di editor 2D.
@export var susun_otomatis: bool = true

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
# Bubble percakapan: ukuran tetap 400x110, close-up memperbesar sprite 1.35x.
const LEBAR_BUBBLE := 400.0
const TINGGI_BUBBLE := 110.0
const SKALA_CLOSEUP := 1.35

const PETA_MATAHARI := "res://Assets/Cutscenes/prolog/adegan_2_peta_matahari.png"

# Hasil audit aset: awalan nama file per pose. Pose tanpa file akan discan di folder.
const KARAKTER := {
	"ali": {"folder": "res://Assets/Characters/player", "idle": "idle", "walk": "walk", "run": "run", "combat": "push", "hurt": "hurt"},
	"ilo": {"folder": "res://Assets/Characters/ilo", "idle": "idle", "walk": "walk", "combat": "push", "hurt": "hurt"},
	"raib": {"folder": "res://Assets/Characters/raib", "idle": "idle", "walk": "walk", "run": "run", "combat": "push", "hurt": "hurt"},
	"seli": {"folder": "res://Assets/Characters/seli", "idle": "idle", "walk": "walk", "run": "run", "combat": "push", "hurt": "hurt"},
	"ily": {"folder": "res://Assets/Characters/ily", "idle": "idle", "walk": "walk", "run": "run", "combat": "push", "hurt": "hurt"},
	"penjaga": {"folder": "res://Assets/Characters/tikus_penjaga", "idle": "idle", "walk": "walk", "hurt": "hurt"},
	"tamus": {"folder": "res://Assets/Characters/tamus", "idle": "idle", "walk": "walk", "run": "run", "combat": "cast", "hurt": "hurt"},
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
@onready var flash_overlay: ColorRect = $FlashOverlay
@onready var fade_overlay: ColorRect = $FadeOverlay
@onready var dialogue_box: PanelContainer = $DialogueBox
@onready var inset_image: TextureRect = $InsetImage
@onready var narrative_text: RichTextLabel = $DialogueBox/MarginContainer/VBoxContainer/NarrativeText
@onready var bubble: PanelContainer = $Bubble
@onready var bubble_nama: Label = $Bubble/Margin/VBox/Nama
@onready var bubble_teks: RichTextLabel = $Bubble/Margin/VBox/Teks
@onready var karakter := {
	"ilo": $CastTemplate/Cast/CharIlo,
	"ali": $CastTemplate/Cast/CharAli,
	"raib": $CastTemplate/Cast/CharRaib,
	"seli": $CastTemplate/Cast/CharSeli,
	"ily": $CastTemplate/Cast/CharIly,
	"penjaga": $CastTemplate/Cast/CharPenjaga,
	"tamus": $CastTemplate/Cast/CharTamus,
}

var _tween_teks: Tween
var _tween_adegan: Tween
var _tween_bicara: Tween
var _tween_bubble_teks: Tween
var _selesai := false
var _menunggu_dialog := false
var _posisi_default := {}
var _flip_default := {}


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


func ganti_latar(path: String) -> void:
	if path != "" and ResourceLoader.exists(path):
		background_picture.texture = load(path)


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
	var lineup_teras := show_portal and tampil.has(karakter["tamus"]) and tampil.has(karakter["raib"])
	var lineup_kejar := show_portal and daftar == DAFTAR_KEJAR
	if susun_otomatis:
		if daftar == DAFTAR_RUANG_TAMU:
			for nama in POSISI_RUANG_TAMU:
				var node: TextureRect = karakter[nama]
				node.position = POSISI_RUANG_TAMU[nama]
				node.flip_h = nama != "ilo"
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


func _tunggu_dialog() -> void:
	_menunggu_dialog = true
	await dialog_dikonfirmasi


func _selesaikan_ketik_bubble() -> void:
	if _tween_bubble_teks:
		_tween_bubble_teks.kill()
		_tween_bubble_teks = null
	bubble.modulate.a = 1.0
	bubble_teks.visible_ratio = 1.0


func _nyalakan_flash() -> void:
	flash_overlay.color.a = 220.0 / 255.0


# Adegan 5: Ilo menunggu di kiri-tengah, Ali & Seli meluncur masuk dari kanan.
func masuk_tergesa_ke_ilo(durasi: float = 0.85) -> void:
	if not cast_template.visible:
		return
	var ilo: TextureRect = karakter["ilo"]
	_ganti_pose(ilo, "ilo", "idle")
	ilo.visible = true
	ilo.position = Vector2(TENGAH_LAYAR.x - LEBAR_SLOT - ilo.size.x * 0.5, DASAR_KARAKTER - ilo.size.y)

	_hapus_tween_adegan()
	_tween_adegan = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var tujuan_x := ilo.position.x + ilo.size.x + 10.0
	var mulai_x := TENGAH_LAYAR.x * 2.0  # di luar layar kanan
	var mulai := true
	for nama in ["ali", "seli"]:
		var node: TextureRect = karakter[nama]
		var path := _path_lari(nama)
		if path == "":
			continue
		node.texture = load(path)
		node.size = node.texture.get_size() * SKALA_KARAKTER
		node.visible = true
		node.flip_h = true  # masuk dari kanan, menghadap Ilo di kiri
		node.position = Vector2(mulai_x, DASAR_KARAKTER - node.size.y)
		mulai_x += LEBAR_SLOT
		var tujuan := Vector2(tujuan_x, DASAR_KARAKTER - node.size.y)
		tujuan_x += node.size.x + 10.0
		if mulai:
			_tween_adegan.tween_property(node, "position", tujuan, durasi)
			mulai = false
		else:
			_tween_adegan.parallel().tween_property(node, "position", tujuan, durasi)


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
func bicara(nama: String, teks: String, durasi_ketik: float = 1.2) -> void:
	var node: TextureRect = karakter.get(nama)
	var di_panggung: bool = cast_template.visible and node != null and node.visible
	if di_panggung:
		_sorot(node)
		var lebar_bubble: float = bubble.size.x if bubble.size.x > 0.0 else LEBAR_BUBBLE
		var tinggi_bubble: float = bubble.size.y if bubble.size.y > 0.0 else TINGGI_BUBBLE
		var pusat_x := node.position.x + node.size.x * 0.5
		bubble.position = Vector2(
			clampf(pusat_x - lebar_bubble * 0.5, 24.0, TENGAH_LAYAR.x * 2.0 - lebar_bubble - 24.0),
			clampf(node.position.y - tinggi_bubble - 18.0, 10.0, 260.0)
		)
	else:
		var lebar_bubble: float = bubble.size.x if bubble.size.x > 0.0 else LEBAR_BUBBLE
		bubble.position = Vector2(clampf(TENGAH_LAYAR.x - lebar_bubble * 0.5, 24.0, TENGAH_LAYAR.x * 2.0 - lebar_bubble - 24.0), 10.0)

	bubble_nama.text = nama.capitalize()
	bubble_teks.text = teks
	bubble_teks.visible_ratio = 0.0
	bubble.modulate.a = 0.0
	bubble.visible = true
	if _tween_bubble_teks:
		_tween_bubble_teks.kill()
	_tween_bubble_teks = create_tween()
	_tween_bubble_teks.tween_property(bubble, "modulate:a", 1.0, 0.15)
	_tween_bubble_teks.tween_property(bubble_teks, "visible_ratio", 1.0, durasi_ketik)


func tutup_bicara() -> void:
	bubble.visible = false
	if _tween_bubble_teks:
		_tween_bubble_teks.kill()
		_tween_bubble_teks = null
	if _tween_bicara:
		_tween_bicara.kill()
		_tween_bicara = null
	for node in karakter.values():
		node.scale = Vector2.ONE


# Close-up: sprite pembicara membesar dari titik kaki, yang lain kembali normal.
func _sorot(node: TextureRect) -> void:
	if _tween_bicara:
		_tween_bicara.kill()
	for n in karakter.values():
		n.scale = Vector2.ONE
	node.pivot_offset = Vector2(node.size.x * 0.5, node.size.y)
	_tween_bicara = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween_bicara.tween_property(node, "scale", Vector2.ONE * SKALA_CLOSEUP, 0.25)


func _path_lari(nama: String) -> String:
	if not KARAKTER.has(nama):
		return ""
	var data: Dictionary = KARAKTER[nama]
	for pose in ["run", "walk"]:
		var prefix: String = data.get(pose, "")
		if prefix != "" and ResourceLoader.exists("%s/%s_2.png" % [data["folder"], prefix]):
			return "%s/%s_2.png" % [data["folder"], prefix]
	return _path_karakter(nama, "idle")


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
	# Input lanjut sama dengan DialogueBox di map gameplay: Spasi, Enter, atau klik kiri.
	var lanjut: bool = (
		event.is_action_pressed("ui_accept") or
		(event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE) or
		(event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	)
	if not lanjut:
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
	if _menunggu_dialog:
		# Klik pertama saat teks bubble masih diketik: selesaikan dulu 100%.
		if _tween_bubble_teks and _tween_bubble_teks.is_running():
			_selesaikan_ketik_bubble()
			return
		_menunggu_dialog = false
		dialog_dikonfirmasi.emit()
		return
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
