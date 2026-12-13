extends StaticBody2D

signal raib_freed

@export var cage_health: int = 100
@export var require_ultimate: bool = true # Hanya hancur oleh Resonansi Matahari (100 damage)

var is_freed: bool = false

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var raib_sprite: AnimatedSprite2D = $RaibSprite
@onready var cage_sprite: AnimatedSprite2D = $CageSprite
@onready var hitbox: Area2D = $Hitbox


func _ready():
	raib_sprite.play("hurt")
	cage_sprite.play("kurungan")
	hitbox.area_entered.connect(_on_hitbox_area_entered)
	cage_sprite.animation_finished.connect(_on_cage_animation_finished)


func _on_hitbox_area_entered(area: Area2D):
	if is_freed:
		return
	
	if area.is_in_group("player_attack"):
		var dmg = area.get_meta("damage") if area.has_meta("damage") else 20
		
		# Jika require_ultimate aktif, hanya Resonansi Matahari (damage >= 100) yang bisa memecahkan segel!
		if require_ultimate and dmg < 100:
			print("Segel kurungan terlalu kuat! Gunakan Resonansi Matahari!")
			return
		
		cage_health = max(cage_health - dmg, 0)
		if cage_health <= 0:
			break_cage()


func break_cage():
	is_freed = true
	collision_shape.set_deferred("disabled", true)
	hitbox.set_deferred("monitoring", false)
	cage_sprite.play("hancur")
	raib_sprite.play("idle")
	raib_freed.emit()
	print("KURUNGAN HANCUR! Putri Bulan (Raib) berhasil diselamatkan!")


func _on_cage_animation_finished():
	if cage_sprite.animation == "hancur":
		cage_sprite.visible = false
