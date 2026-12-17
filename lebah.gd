extends CharacterBody2D

@export var max_health: int = 40
@export var patrol_speed: float = 95.0
@export var chase_speed: float = 145.0
@export var patrol_distance: float = 140.0
@export var detect_range: float = 190.0 # Jarak lebah mulai sadar & mengejar Ali
@export var attack_range: float = 48.0  # Jarak lebah mulai menyengat
@export var hover_amplitude: float = 18.0
@export var hover_speed: float = 4.0
@export var contact_damage: int = 20
@export var attack_cooldown: float = 1.2

var current_health: int = 40
var start_position: Vector2
var direction: int = -1
var time_passed: float = 0.0
var is_dead: bool = false
var is_attacking: bool = false
var can_attack: bool = true
var player: Node2D = null

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox
@onready var hurtbox: Area2D = $Hurtbox


func _ready():
	current_health = max_health
	start_position = global_position
	animated_sprite.play("fly")
	
	# Cari Player otomatis
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]
	else:
		player = get_tree().current_scene.get_node_or_null("Player")
	
	hitbox.body_entered.connect(_on_hitbox_body_entered)
	hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	animated_sprite.animation_finished.connect(_on_animation_finished)


func _physics_process(delta):
	if is_dead:
		velocity.y += 600.0 * delta
		move_and_slide()
		return
	
	time_passed += delta
	
	# Cek apakah Ali ada di dalam jangkauan deteksi lebah
	if player != null and player.current_health > 0:
		var to_player = player.global_position - global_position
		var dist = to_player.length()
		
		if dist <= attack_range and can_attack and not is_attacking:
			_start_attack(player)
			return
		elif dist <= detect_range and not is_attacking:
			# Mengejar Ali!
			var dir_vec = to_player.normalized()
			velocity = dir_vec * chase_speed
			animated_sprite.flip_h = dir_vec.x < 0
			if animated_sprite.animation != "fly":
				animated_sprite.play("fly")
			move_and_slide()
			return
	
	if is_attacking:
		velocity = velocity.move_toward(Vector2.ZERO, 300.0 * delta)
		move_and_slide()
		return
	
	# Jika Ali jauh, lanjut patroli bolak-balik
	velocity.x = direction * patrol_speed
	if global_position.x <= start_position.x - patrol_distance:
		direction = 1
	elif global_position.x >= start_position.x + patrol_distance:
		direction = -1
	
	var target_y = start_position.y + sin(time_passed * hover_speed) * hover_amplitude
	velocity.y = (target_y - global_position.y) * 5.0
	animated_sprite.flip_h = direction < 0
	move_and_slide()


func _start_attack(target: Node2D):
	is_attacking = true
	can_attack = false
	velocity = Vector2.ZERO
	animated_sprite.flip_h = target.global_position.x < global_position.x
	
	if animated_sprite.sprite_frames.has_animation("attack"):
		animated_sprite.play("attack")
	
	# Beri damage langsung jika Ali masih menempel di hitbox
	for body in hitbox.get_overlapping_bodies():
		if body.is_in_group("player") or body.name == "Player":
			if body.has_method("take_damage"):
				body.take_damage(contact_damage)
				break
	
	# Pengaman jika animasi attack selesai/tidak ada
	await get_tree().create_timer(0.35).timeout
	is_attacking = false
	if not is_dead:
		animated_sprite.play("fly")
	
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true


func _on_animation_finished():
	if animated_sprite.animation == "attack":
		is_attacking = false
		if not is_dead:
			animated_sprite.play("fly")


func _on_hitbox_body_entered(body):
	if is_dead:
		return
	if body.is_in_group("player") or body.name == "Player":
		if body.has_method("take_damage"):
			body.take_damage(contact_damage)


func _on_hurtbox_area_entered(area: Area2D):
	if is_dead:
		return
	
	var is_attack = area.is_in_group("player_attack") or area.name in [
		"SmashHitbox", "PunchHitbox", "LightningHitbox", "UltimateHitbox"
	]
	if is_attack:
		var dmg = int(area.get_meta("damage")) if area.has_meta("damage") else 20
		take_damage(dmg)


func take_damage(amount: int):
	if is_dead:
		return
	current_health = max(current_health - amount, 0)
	
	var tween = create_tween()
	animated_sprite.modulate = Color(1.0, 0.3, 0.3)
	tween.tween_property(animated_sprite, "modulate", Color.WHITE, 0.15)
	
	if current_health <= 0:
		die()


func die():
	is_dead = true
	hitbox.set_deferred("monitoring", false)
	hurtbox.set_deferred("monitoring", false)
	if animated_sprite.sprite_frames.has_animation("hurt"):
		animated_sprite.play("hurt")
	
	var fade = create_tween()
	fade.tween_property(animated_sprite, "modulate:a", 0.0, 0.5)
	await get_tree().create_timer(0.55).timeout
	queue_free()
