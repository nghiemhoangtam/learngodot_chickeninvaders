extends Area2D

var weapon: WeaponType
var stats: WeaponLevel   # dữ liệu cấp do người bắn truyền vào

func _ready():
	$Sprite2D.texture = stats.texture if stats.texture else weapon.bullet_texture
	scale = stats.bullet_scale
	modulate = stats.tint
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)
	area_entered.connect(_on_area_entered)

func _physics_process(delta):
	position += Vector2.UP.rotated(rotation) * weapon.speed * delta

func _on_area_entered(area):
	if area.is_in_group("chickens"):
		area.take_damage(stats.damage)
		if not stats.pierce:
			queue_free()
