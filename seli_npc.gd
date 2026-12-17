extends Node2D

@export var follow_enabled: bool = true
@export var follow_distance: float = 85.0
@export var walk_speed: float = 130.0
@export var run_speed: float = 230.0
@export var run_threshold: float = 180.0

@export var seli_portrait: Texture2D
@export var is_scared: bool = false

# Tulis petunjuk Av khusus untuk level ini langsung dari Inspector!
@export_multiline var default_av_tip: String = ""

var player: Node2D = null
var danger_count: int = 0
var last_tip: String = ""

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var danger_sensor: Area2D = $DangerSensor
@onready var ask_hint_label: Label = get_node_or_null("AskHintLabel")
@onready var dialogue_box = get_tree().current_scene.get_node_or_null("CanvasLayer/DialogueBox")


func _ready():
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]
	else:
		player = get_tree().current_scene.get_node_or_null("Player")
	
	if danger_sensor:
		danger_sensor.body_entered.connect(_on_danger_entered)
		danger_sensor.body_exited.connect(_on_danger_exited)
	
	# Simpan petunjuk bawaan level sebagai tips awal untuk tombol [T]
	if default_av_tip != "":
		last_tip = default_av_tip
	
	if ask_hint_label:
		ask_hint_label.visible = (last_tip != "")
	
	_play_anim("idle")


func _unhandled_input(event):
	# Tekan tombol T untuk tanya ulang petunjuk dari Av ke Seli
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_T:
		# Jangan memicu kalau kotak dialog sedang terbuka
		if dialogue_box != null and dialogue_box.visible:
			return
		
		var tip_to_say = last_tip if last_tip != "" else default_av_tip
		if tip_to_say != "":
			say_av_tip(tip_to_say)


func _physics_process(delta):
	if player == null:
		return
	
	var diff_x = player.global_position.x - global_position.x
	var abs_dist = abs(diff_x)
	if abs_dist > 5.0:
		animated_sprite.flip_h = diff_x < 0
	
	# Sembunyikan label [T] saat dialog sedang aktif
	if ask_hint_label:
		var dlg_open = dialogue_box != null and dialogue_box.visible
		ask_hint_label.visible = (last_tip != "" or default_av_tip != "") and not dlg_open
	
	if is_scared or danger_count > 0:
		_play_anim("takut")
		return
	
	if not follow_enabled:
		_play_anim("idle")
		return
	
	if abs_dist > follow_distance:
		var dir = sign(diff_x)
		var speed = run_speed if abs_dist > run_threshold else walk_speed
		global_position.x += dir * speed * delta
		global_position.y = lerp(global_position.y, player.global_position.y, 6.0 * delta)
		
		if abs_dist > run_threshold:
			_play_anim("run")
		else:
			_play_anim("walk")
	else:
		_play_anim("idle")


func _play_anim(anim_name: String):
	if animated_sprite.sprite_frames.has_animation(anim_name):
		if animated_sprite.animation != anim_name:
			animated_sprite.play(anim_name)
	elif animated_sprite.sprite_frames.has_animation("idle"):
		if animated_sprite.animation != "idle":
			animated_sprite.play("idle")


# ==========================================
# SENSOR BAHAYA
# ==========================================
func _on_danger_entered(body):
	if _is_enemy(body):
		danger_count += 1


func _on_danger_exited(body):
	if _is_enemy(body):
		danger_count = max(danger_count - 1, 0)


func _is_enemy(body: Node) -> bool:
	if body == null:
		return false
	return body.is_in_group("enemy") or body.name in ["Lebah", "Gorilla", "Tamus", "Tikus"] or body.name.begins_with("Lebah")


# ==========================================
# PETUNJUK DARI AV (OTOMATIS & TANYA ULANG)
# ==========================================
func set_scared(value: bool):
	is_scared = value


func say_av_tip(tip_text: String):
	if dialogue_box == null:
		dialogue_box = get_tree().current_scene.get_node_or_null("CanvasLayer/DialogueBox")
	if dialogue_box == null:
		return
	
	last_tip = tip_text
	var lines = [
		{
			"name": "Seli",
			"text": tip_text,
			"portrait": seli_portrait
		}
	]
	dialogue_box.start_dialogue(lines)
