extends PanelContainer

signal dialogue_started
signal dialogue_finished

@export var typing_speed: float = 0.03 # Kecepatan muncul huruf per detik

var dialogue_queue: Array = []
var current_index: int = 0
var is_typing: bool = false
var full_text: String = ""

@onready var portrait: TextureRect = $MarginContainer/HBoxContainer/Portrait
@onready var name_label: Label = $MarginContainer/HBoxContainer/VBoxContainer/NameLabel
@onready var text_label: Label = $MarginContainer/HBoxContainer/VBoxContainer/TextLabel
@onready var hint_label: Label = $MarginContainer/HBoxContainer/VBoxContainer/HintLabel


func _ready():
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS # Tetap berjalan meski game di-pause saat dialog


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
		if is_typing:
			# Jika masih mengetik, langsung tampilkan seluruh kalimat
			is_typing = false
			text_label.text = full_text
			hint_label.visible = true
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
	
	if pause_game:
		get_tree().paused = true
	
	dialogue_started.emit()
	_show_current_line()


func _show_current_line():
	if current_index >= dialogue_queue.size():
		end_dialogue()
		return
	
	var line = dialogue_queue[current_index]
	name_label.text = line.get("name", "")
	full_text = line.get("text", "")
	
	# Tampilkan potret wajah jika ada
	if line.has("portrait") and line["portrait"] != null:
		portrait.texture = line["portrait"]
		portrait.visible = true
	else:
		portrait.visible = false
	
	text_label.text = ""
	hint_label.visible = false
	is_typing = true
	_type_text()


func _type_text():
	for i in range(full_text.length()):
		if not is_typing or not visible:
			return
		text_label.text += full_text[i]
		await get_tree().create_timer(typing_speed).timeout
	
	is_typing = false
	hint_label.visible = true


func end_dialogue():
	visible = false
	is_typing = false
	get_tree().paused = false
	dialogue_finished.emit()
