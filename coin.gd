extends Area2D

# Xu vàng rơi từ gà chết: rơi chậm xuống, tự vẽ bằng code (không cần ảnh), nhặt để cộng xu + điểm.
@export var value = 1
@export var fall_speed = 420.0
var drift = 0.0
var spin = 0.0

func _ready():
	fall_speed *= randf_range(0.8, 1.25)
	drift = randf_range(-60, 60)
	body_entered.connect(_on_body_entered)
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)

func _physics_process(delta):
	position.y += fall_speed * delta
	position.x += drift * delta
	spin += delta * 6.0
	queue_redraw()

func _draw():
	# xoay quanh trục dọc: bề ngang co giãn theo cos
	var w = 14.0 * abs(cos(spin)) + 2.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(w / 14.0, 1.0))
	draw_circle(Vector2.ZERO, 14.0, Color(1.0, 0.8, 0.15))
	draw_circle(Vector2.ZERO, 9.5, Color(1.0, 0.92, 0.5))

func _on_body_entered(body):
	if body.has_method("pick_coin"):
		body.pick_coin(value)
		queue_free()
