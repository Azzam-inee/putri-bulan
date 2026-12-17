extends CharacterBody2D

signal tamus_defeated

@export var max_health: int = 250
@export var move_speed: float = 85.0
@export var preferred_distance: float = 200.0
@export var min_shoot_distance: float = 110.0 # Jangan tembak bola jika Ali terlalu menempel!
@export var attack_cooldown: float = 2.4
@export var bola_energi_scene: PackedScene = preload("res://bola_energi.tscn")

var current_health: int = 250
var gravity: float = 980.0
var is_casting: bool = false
var is_hurt: bool = false
var is_defeated: bool = false
var can_attack: bool = true
var target_player: CharacterBody2D = null

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var portal_sprite: AnimatedSprite2D = $PortalSprite
@onready var muzzle_point: Marker2D = $MuzzlePoint
@onready var hurtbox: Area2D = $Hurtbox
@onready var detection_area: Area2D = $DetectionArea


func _ready():
	current_health = max_health
	portal_sprite.visible = false
	
	animated_sprite.animation_finished.connect(_on_animation_finished)
	portal_sprite.animation_finished.connect(_on_portal_animation_finished)
	hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	detection_area.body_entered.connect(_on_detection_body_entered)
	detection_area.body_exited.connect(_on_detection_body_exited)
	
	animated_sprite.play("idle")


func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravity * delta

	if is_defeated:
		velocity.x = 0
		move_and_slide()
		return

	if is_hurt or is_casting:
		velocity.x = 0
	elif target_player != null and target_player.current_health > 0:
		var distance_x = target_player.global_position.x - global_position.x
		var abs_dist = abs(distance_x)
		var direction_x = sign(distance_x)
		
		# Hadap ke arah Ali
		if direction_x != 0:
			var facing_left = direction_x < 0
			animated_sprite.flip_h = facing_left
			muzzle_point.position.x = -35 if facing_left else 35
			portal_sprite.position.x = 50 if facing_left else -50
		
		# Jika Ali terlalu menempel, mundur menjauh dulu (jika tidak mentok dinding)
		if abs_dist < min_shoot_distance:
			if not is_on_wall():
				velocity.x = -direction_x * move_speed
				if animated_sprite.animation != "walk":
					animated_sprite.play("walk")
			else:
				velocity.x = 0
				if can_attack and is_on_floor():
					start_cast_attack()
		# Jika jarak ideal dan siap menyerang, tembakkan Bola Energi Hijau
		elif can_attack and is_on_floor():
			start_cast_attack()
		# Jika terlalu jauh, dekati Ali
		elif abs_dist > preferred_distance + 40:
			velocity.x = direction_x * move_speed
			if animated_sprite.animation != "walk":
				animated_sprite.play("walk")
		else:
			velocity.x = 0
			if animated_sprite.animation != "idle":
				animated_sprite.play("idle")
	else:
		velocity.x = 0
		if animated_sprite.animation != "idle":
			animated_sprite.play("idle")

	move_and_slide()


# ==========================================
# SERANGAN ENERGI HIJAU TAMUS
# ==========================================
func start_cast_attack():
	if is_defeated:
		return
	is_casting = true
	can_attack = false
	velocity.x = 0
	animated_sprite.play("cast")
	
	await get_tree().create_timer(0.35).timeout
	if is_casting and not is_defeated and bola_energi_scene != null:
		spawn_energy_ball()
		
		# Fase 2 (HP <= 50%): tembak bola kedua
		if current_health <= max_health / 2 and not is_defeated:
			await get_tree().create_timer(0.3).timeout
			if not is_defeated:
				spawn_energy_ball()
	
	if is_defeated:
		return
	var cd = attack_cooldown * 0.75 if current_health <= max_health / 2 else attack_cooldown
	await get_tree().create_timer(cd).timeout
	if not is_defeated:
		can_attack = true


func spawn_energy_ball():
	var ball = bola_energi_scene.instantiate()
	ball.global_position = muzzle_point.global_position
	ball.direction = -1 if animated_sprite.flip_h else 1
	get_parent().add_child(ball)


# ==========================================
# MENERIMA SERANGAN & MUNDUR KE PORTAL
# ==========================================
func _on_hurtbox_area_entered(area: Area2D):
	print("Hurtbox Tamus tersentuh oleh: ", area.name, " | Groups: ", area.get_groups())
	if is_defeated or is_hurt:
		return
	
	if area.is_in_group("player_attack"):
		var dmg = area.get_meta("damage") if area.has_meta("damage") else 25
		take_damage(dmg)


func take_damage(amount: int):
	if is_defeated:
		return
	
	current_health = max(current_health - amount, 0)
	print("Tamus kena serangan! Sisa HP Tamus: ", current_health)
	
	# Kilat merah singkat saat kena pukul
	var hit_tween = create_tween()
	animated_sprite.modulate = Color(1.0, 0.3, 0.3)
	hit_tween.tween_property(animated_sprite, "modulate", Color.WHITE, 0.2)
	
	# Fase 2 (HP <= 50%): buka portal hijau di belakang Tamus
	if current_health <= max_health / 2 and not portal_sprite.visible and current_health > 0:
		portal_sprite.visible = true
		portal_sprite.play("buka")
		print("Portal Tamus mulai tidak stabil!")
	
	if current_health <= 0:
		defeat_tamus()
		return
	
	is_casting = false
	is_hurt = true
	animated_sprite.play("hurt")


func defeat_tamus():
	if is_defeated:
		return
	is_defeated = true
	is_casting = false
	is_hurt = false
	can_attack = false
	hurtbox.set_deferred("monitoring", false)
	hurtbox.set_deferred("monitorable", false)
	animated_sprite.play("idle")
	tamus_defeated.emit()
	print("Tamus terdesak dan mundur masuk ke dalam portal!")
	
	portal_sprite.visible = true
	portal_sprite.play("tutup")
	var tween = create_tween()
	tween.tween_property(animated_sprite, "modulate:a", 0.0, 0.5)
	
	await get_tree().create_timer(0.8).timeout
	if is_instance_valid(self):
		queue_free()


func _on_animation_finished():
	if animated_sprite.animation == "cast":
		is_casting = false
	elif animated_sprite.animation == "hurt":
		is_hurt = false


func _on_portal_animation_finished():
	if portal_sprite.animation == "buka":
		portal_sprite.play("loop")
	elif portal_sprite.animation == "tutup":
		queue_free()


# ==========================================
# DETEKSI KEBERADAAN ALI
# ==========================================
func _on_detection_body_entered(body):
	if body.is_in_group("player") or body.name == "Player":
		target_player = body


func _on_detection_body_exited(body):
	if body == target_player:
		target_player = null
