extends Area2D

@export var damage = 3

func _ready():
	# Tên lửa thật (không phải nổ làm cảnh của boss): xóa mọi đạn địch trên màn hình
	if monitoring:
		for projectile in get_tree().get_nodes_in_group("enemy_projectiles"):
			projectile.pop()
		for rock in get_tree().get_nodes_in_group("asteroids"):
			rock.blow_up()
	area_entered.connect(_on_area_entered)
	$Fire.emitting = true
	await get_tree().create_timer(1.6).timeout   # chờ lửa tan hết
	queue_free()

func _on_area_entered(area):
	if area.is_in_group("chickens"):
		area.take_damage(damage)
