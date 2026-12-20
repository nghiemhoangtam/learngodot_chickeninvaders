extends Area2D

# Tên lửa nổ toàn màn hình: trừ máu mọi gà (không dùng vùng va chạm), xóa trứng/đạn địch.
# Damage gốc 50 nhân theo hệ số máu hiện tại (level + số người chơi) để vẫn hạ được gà bền nhất; boss chỉ mất máu.
@export var damage = 50
var shooter   # người bắn tên lửa

func _ready():
	# Tên lửa thật (không phải nổ làm cảnh của boss): xóa mọi đạn địch trên màn hình
	if monitoring:
		get_tree().call_group("camera", "shake", 18.0, 0.6)
		for projectile in get_tree().get_nodes_in_group("enemy_projectiles"):
			projectile.pop()
		for rock in get_tree().get_nodes_in_group("asteroids"):
			rock.rocket_hit(damage)
		for chicken in get_tree().get_nodes_in_group("chickens"):
			# boss không nhân hệ số level (máu boss không theo level), gà thường thì có
			var scale = Game.player_health_scale() if chicken.has_method("_attack") else Game.health_scale()
			chicken.take_damage(ceili(damage * scale), shooter)
	$Fire.emitting = true
	await get_tree().create_timer(1.6).timeout   # chờ lửa tan hết
	queue_free()
