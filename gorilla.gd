extends CharacterBody2D

signal gorilla_purified

@export var max_health: int = 120
@export var move_speed: float = 80.0
@export var attack_range: float = 75.0
@export var smash_damage: int = 20

var current_health: int = 120
var gravity: float = 980.0
var is_purified: bool = false # false = Gorila Gelap, true = Gorila Normal (baik)
var is_attacking: bool = false
var is_hurt: bool = false
var target_player: CharacterBody2D = null

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hurtbox: Area2D = $Hurtbox
@onready var smash_hitbox: Area2D = $SmashHitbox
@onready var detection_area: Area2D = $DetectionArea


func _ready():
	current_health = max_health
	smash_hitbox.monitoring = false
	
	animated_sprite.animation_finished.connect(_on_animation_finished)
	hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	smash_hitbox.body_entered.connect(_on_smash_hitbox_body_entered)
	detection_area.body_entered.connect(_on_detection_body_entered)
	detection_area.body_exited.connect(_on_detection_body_exited)
	
	animated_sprite.play("dark_idle")


func _physics_process(delta):
	# Gravitasi
	if not is_on_floor():
		velocity.y += gravity * delta

	# JIKA SUDAH JADI GORILA NORMAL (BAIK): Berhenti menyerang & ramah ke Ali
	if is_purified:
		velocity.x = 0
		move_and_slide()
		if animated_sprite.animation != "normal_idle":
			animated_sprite.play("normal_idle")
		return

	# LOGIKA GORILA GELAP (MENGAMUK)
	if is_hurt or is_attacking:
		velocity.x = 0
	elif target_player != null and target_player.current_health > 0:
		var distance_x = target_player.global_position.x - global_position.x
		var direction_x = sign(distance_x)
		
		# Hadap ke arah Ali
		if direction_x != 0:
			var facing_left = direction_x < 0
			animated_sprite.flip_h = facing_left
			smash_hitbox.position.x = -40 if facing_left else 40
		
		# Jika sudah dekat dengan Ali, hantam tanah (Smash)!
		if abs(distance_x) <= attack_range and is_on_floor():
			start_smash_attack()
		else:
			velocity.x = direction_x * move_speed
			if animated_sprite.animation != "dark_walk":
				animated_sprite.play("dark_walk")
	else:
		velocity.x = 0
		if animated_sprite.animation != "dark_idle":
			animated_sprite.play("dark_idle")

	move_and_slide()


# ==========================================
# SERANGAN HANTAMAN TANAH (SMASH)
# ==========================================
func start_smash_attack():
	is_attacking = true
	velocity.x = 0
	animated_sprite.play("dark_smash")
	
	# Aktifkan hitbox hantaman saat tangan gorila menyentuh tanah (sekitar 0.25 detik)
	await get_tree().create_timer(0.25).timeout
	if is_attacking and not is_purified:
		smash_hitbox.monitoring = true
		await get_tree().create_timer(0.2).timeout
		smash_hitbox.monitoring = false


func _on_smash_hitbox_body_entered(body):
	if body.is_in_group("player") or body.name == "Player":
		if body.has_method("take_damage"):
			body.take_damage(smash_damage)


# ==========================================
# MENERIMA SERANGAN DARI ALI & PEMURNIAN
# ==========================================
func _on_hurtbox_area_entered(area: Area2D):
	if is_purified or is_hurt:
		return
	
	# Cek apakah area yang mengenai gorila adalah serangan Ali
	if area.is_in_group("player_attack"):
		var dmg = area.get_meta("damage") if area.has_meta("damage") else 20
		take_damage(dmg)


func take_damage(amount: int):
	current_health = max(current_health - amount, 0)
	print("HP Gorila Gelap: ", current_health)
	
	if current_health <= 0:
		purify_gorilla()
		return
	
	is_attacking = false
	smash_hitbox.monitoring = false
	is_hurt = true
	animated_sprite.play("dark_hurt")


func purify_gorilla():
	is_purified = true
	is_attacking = false
	is_hurt = false
	smash_hitbox.monitoring = false
	animated_sprite.play("normal_idle")
	gorilla_purified.emit()
	print("Energi gelap menghilang! Gorila kembali normal dan baik!")
	
	# Otomatis membuka skill Pukulan Berdentum untuk Ali (sesuai Adegan 14)
	if target_player != null and target_player.has_method("unlock_skill"):
		target_player.unlock_skill("pukulan_berdentum")


func _on_animation_finished():
	if animated_sprite.animation == "dark_smash":
		is_attacking = false
	elif animated_sprite.animation == "dark_hurt":
		is_hurt = false


# ==========================================
# DETEKSI KEBERADAAN ALI
# ==========================================
func _on_detection_body_entered(body):
	if body.is_in_group("player") or body.name == "Player":
		target_player = body


func _on_detection_body_exited(body):
	if body == target_player:
		target_player = null
