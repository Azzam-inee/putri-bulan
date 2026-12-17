extends CharacterBody2D

@export var max_health: int = 120
@export var walk_speed: float = 80.0
@export var chase_speed: float = 120.0
@export var patrol_distance: float = 160.0
@export var detect_range: float = 280.0
@export var attack_range: float = 65.0
@export var contact_damage: int = 20
@export var attack_cooldown: float = 1.5
@export var gravity: float = 980.0

var current_health: int = 120
var start_position: Vector2
var direction: int = -1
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
	
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]
	else:
		player = get_tree().current_scene.get_node_or_null("Player")
	
	hitbox.body_entered.connect(_on_hitbox_body_entered)
	hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	animated_sprite.animation_finished.connect(_on_animation_finished)
	
	_play_anim("idle")


func _physics_process(delta):
	# Gravitasi agar gorila selalu menapak tanah
	if not is_on_floor():
		velocity.y += gravity * delta
	
	if is_dead:
		velocity.x = 0
		move_and_slide()
		return
	
	if is_attacking:
		velocity.x = move_toward(velocity.x, 0, 300.0 * delta)
		move_and_slide()
		return
	
	# Deteksi Ali
	if player != null and player.current_health > 0:
		var diff_x = player.global_position.x - global_position.x
		var dist = abs(diff_x)
		var height_diff = abs(player.global_position.y - global_position.y)
		
		if dist <= attack_range and height_diff < 80.0 and can_attack:
			_start_attack(player)
			return
		elif dist <= detect_range and height_diff < 120.0:
			direction = sign(diff_x) if diff_x != 0 else direction
			velocity.x = direction * chase_speed
			animated_sprite.flip_h = direction < 0
			_play_anim("walk")
			move_and_slide()
			return
	
	# Patroli bolak-balik di wilayahnya
	velocity.x = direction * walk_speed
	if global_position.x <= start_position.x - patrol_distance:
		direction = 1
	elif global_position.x >= start_position.x + patrol_distance:
		direction = -1
	
	animated_sprite.flip_h = direction < 0
	_play_anim("walk")
	move_and_slide()


func _start_attack(target: Node2D):
	is_attacking = true
	can_attack = false
	velocity.x = 0
	animated_sprite.flip_h = target.global_position.x < global_position.x
	_play_anim("attack")
	
	await get_tree().create_timer(0.2).timeout
	if not is_dead and target != null and abs(target.global_position.x - global_position.x) <= attack_range + 20.0:
		if target.has_method("take_damage"):
			target.take_damage(contact_damage)
	
	await get_tree().create_timer(0.35).timeout
	is_attacking = false
	if not is_dead:
		_play_anim("idle")
	
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true


func _on_animation_finished():
	if animated_sprite.animation == "attack" and not is_dead:
		is_attacking = false
		_play_anim("idle")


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
		"SmashHitbox", "PunchHitbox", "UltimateHitbox"
	]
	if is_attack:
		var dmg = int(area.get_meta("damage")) if area.has_meta("damage") else 25
		take_damage(dmg)


func take_damage(amount: int):
	if is_dead:
		return
	current_health = max(current_health - amount, 0)
	
	var tween = create_tween()
	animated_sprite.modulate = Color(1.0, 0.35, 0.35)
	tween.tween_property(animated_sprite, "modulate", Color.WHITE, 0.15)
	
	if current_health <= 0:
		die()


func die():
	is_dead = true
	hitbox.set_deferred("monitoring", false)
	hurtbox.set_deferred("monitoring", false)
	
	# Buka skill Teknik Kinetik setelah Gorila berhasil dikalahkan!
	if player != null and player.has_method("unlock_skill"):
		player.unlock_skill("teknik_kinetik")
	
	_play_anim("hurt")
	
	var fade = create_tween()
	fade.tween_property(animated_sprite, "modulate:a", 0.0, 0.7)
	await get_tree().create_timer(0.75).timeout
	queue_free()


func _play_anim(anim_name: String):
	if animated_sprite.sprite_frames and animated_sprite.sprite_frames.has_animation(anim_name):
		if animated_sprite.animation != anim_name:
			animated_sprite.play(anim_name)
