extends Area2D

var weapon: WeaponType
var shooter   # người bắn, để cộng điểm khi giết gà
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
	if area.is_in_group("chickens") or area.is_in_group("asteroids"):
		_hit_effect()
		area.take_damage(stats.damage, shooter)
		# đạn xuyên vẫn bị thiên thạch lửa (không vỡ) chặn lại
		if not stats.pierce or area.is_in_group("indestructible"):
			queue_free()

# Tia lửa nhỏ tỏe ra khi đạn trúng (không chớp sáng trắng); màu theo màu đạn
func _hit_effect():
	var color = Color(1.0, 0.6, 0.15).lerp(modulate, 0.3)
	Fx.debris(get_parent(), global_position, color, 7, 190.0, 2.5)   # không glow: glow cộng sáng nên bị cháy thành đốm trắng
