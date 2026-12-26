extends PanelContainer

signal dialogue_started
signal dialogue_finished

const DETIK_PER_KARAKTER := 0.04
const DURASI_KETIK_MIN := 0.5
const COOLDOWN_INPUT := 0.15

var dialogue_queue: Array = []
var current_index: int = 0
var is_typing: bool = false
var full_text: String = ""
var _type_tween: Tween
var _input_cooldown := 0.0

@onready var portrait: TextureRect = $MarginContainer/HBoxContainer/Portrait
@onready var name_label: Label = $MarginContainer/HBoxContainer/VBoxContainer/NameLabel
@onready var text_label: Label = $MarginContainer/HBoxContainer/VBoxContainer/TextLabel
@onready var hint_label: Label = $MarginContainer/HBoxContainer/VBoxContainer/HintLabel


func _ready():
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS # Tetap berjalan meski game di-pause saat dialog


func _process(delta: float) -> void:
	if _input_cooldown > 0.0:
		_input_cooldown = maxf(0.0, _input_cooldown - delta)


func _input(event):
	if not visible:
		return
	
	# Lanjut dialog dengan tombol Spasi, Enter, atau Klik Kiri Mouse
	var advance_pressed = (
		event.is_action_pressed("ui_accept") or
		(event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE) or
		(event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	)
	
	if advance_pressed:
		get_viewport().set_input_as_handled()
		if _input_cooldown > 0.0:
			return
		if is_typing:
			# Input pertama hanya menyelesaikan ketikan, bukan mengganti baris.
			_finish_typing()
		else:
			# Jika kalimat sudah penuh, lanjut ke baris dialog berikutnya
			current_index += 1
			_show_current_line()


# Fungsi utama untuk memulai percakapan
# Format lines: [ {"name": "Ali", "text": "Halo Seli!", "portrait": texture}, ... ]
func start_dialogue(lines: Array, pause_game: bool = true):
	if lines.is_empty():
		return
	
	dialogue_queue = lines
	current_index = 0
	visible = true
	_input_cooldown = 0.0
	
	if pause_game:
		get_tree().paused = true
	
	dialogue_started.emit()
	_show_current_line()


func _show_current_line():
	if current_index >= dialogue_queue.size():
		end_dialogue()
		return
	if _type_tween and _type_tween.is_valid():
		_type_tween.kill()
	_type_tween = null
	
	var line = dialogue_queue[current_index]
	name_label.text = line.get("name", "")
	full_text = line.get("text", "")
	
	# Tampilkan potret wajah jika ada
	if line.has("portrait") and line["portrait"] != null:
		portrait.texture = line["portrait"]
		portrait.visible = true
	else:
		portrait.visible = false
	
	text_label.text = full_text
	text_label.visible_characters = 0
	hint_label.visible = false
	is_typing = true
	var duration := maxf(DURASI_KETIK_MIN, full_text.length() * DETIK_PER_KARAKTER)
	_type_tween = create_tween()
	_type_tween.tween_property(text_label, "visible_characters", full_text.length(), duration)
	_type_tween.tween_callback(_finish_typing)


func _finish_typing():
	if _type_tween and _type_tween.is_valid():
		_type_tween.kill()
	_type_tween = null
	text_label.visible_characters = -1
	is_typing = false
	hint_label.visible = true
	_input_cooldown = COOLDOWN_INPUT


func end_dialogue():
	if _type_tween and _type_tween.is_valid():
		_type_tween.kill()
	_type_tween = null
	visible = false
	is_typing = false
	get_tree().paused = false
	dialogue_finished.emit()
