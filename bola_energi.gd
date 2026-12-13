extends Area2D

@export var speed: float = 220.0
@export var damage: int = 20

var direction: int = -1 # -1 = ke kiri, 1 = ke kanan
var is_destroyed: bool = false

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready():
	animated_sprite.play("loop")
	animated_sprite.flip_h = direction < 0
	body_entered.connect(_on_body_entered)
	animated_sprite.animation_finished.connect(_on_animation_finished)
	
	# Hancur otomatis setelah 4 detik jika tidak mengenai apapun
	await get_tree().create_timer(4.0).timeout
	if not is_destroyed:
		destroy_ball()


func _physics_process(delta):
	if not is_destroyed:
		position.x += direction * speed * delta


func _on_body_entered(body):
	if is_destroyed:
		return
	
	# Jika mengenai Ali (termasuk saat memakai Tameng Transparan)
	if body.is_in_group("player") or body.name == "Player":
		if body.has_method("take_damage"):
			body.take_damage(damage)
		destroy_ball()
	# Jika menabrak dinding / tanah
	elif body is StaticBody2D or body is TileMapLayer:
		destroy_ball()


func destroy_ball():
	if is_destroyed:
		return
	is_destroyed = true
	set_deferred("monitoring", false)
	animated_sprite.play("hancur")


func _on_animation_finished():
	if animated_sprite.animation == "hancur":
		queue_free()
