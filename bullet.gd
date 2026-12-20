extends Area2D

var weapon: WeaponType

func _ready():
	$Sprite2D.texture = weapon.bullet_texture
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)
	area_entered.connect(_on_area_entered)

func _physics_process(delta):
	position += Vector2.UP.rotated(rotation) * weapon.speed * delta

func _on_area_entered(area):
	if area.is_in_group("chickens"):
		area.take_damage(weapon.damage)
		if not weapon.pierce:
			queue_free()
