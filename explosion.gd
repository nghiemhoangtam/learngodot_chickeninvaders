extends Area2D

@export var damage = 3

func _ready():
	area_entered.connect(_on_area_entered)
	$Fire.emitting = true
	await get_tree().create_timer(1.6).timeout   # chờ lửa tan hết
	queue_free()

func _on_area_entered(area):
	if area.is_in_group("chickens"):
		area.take_damage(damage)
