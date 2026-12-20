extends Area2D

@export var flight_time = 0.9
@export var curve = 260.0
@export var explosion_scene: PackedScene
var shooter
var time = 0.0
var start: Vector2
var middle: Vector2
var target: Vector2

func _physics_process(delta):
	if time == 0.0:
		plan_path()

	time += delta
	var t = min(time / flight_time, 1.0)   # đi từ 0 đến 1
	t = t * t                              # chậm trước, nhanh sau

	var a = start.lerp(middle, t)
	var b = middle.lerp(target, t)
	global_position = a.lerp(b, t)
	rotation = (b - a).angle() + PI / 2    # quay mũi theo hướng bay

	if time >= flight_time:
		explode()

func plan_path():
	start = global_position
	target = get_viewport_rect().size / 2
	var side = (target - start).orthogonal().normalized() * curve
	if side.y > 0:
		side = -side   # luôn uốn lên trên
	middle = (start + target) / 2 + side

func explode():
	Audio.play("rocket_explosion")
	var explosion = explosion_scene.instantiate()
	explosion.shooter = shooter
	explosion.position = global_position
	get_tree().current_scene.add_child(explosion)
	queue_free()
