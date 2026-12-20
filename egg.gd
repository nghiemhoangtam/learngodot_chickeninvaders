extends Area2D

@export var speed = 250.0
var direction = Vector2.DOWN   # boss đổi hướng để bắn xiên/nhắm

func _ready():
	add_to_group("enemy_projectiles")
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	position += direction * speed * delta   # mặc định hướng xuống

func _on_body_entered(body):
	if body.has_method("take_damage"):
		body.take_damage()
		pop()

# Vỡ trứng: chớp vàng + mảnh vỏ trắng và lòng đỏ bắn ra. Tên lửa cũng gọi hàm này.
func pop():
	var parent = get_parent()
	Fx.flash(parent, global_position, 40.0, Color(1.0, 0.85, 0.3))
	Fx.debris(parent, global_position, Color(1.0, 0.97, 0.9), 8, 180.0, 3.0)
	Fx.debris(parent, global_position, Color(1.0, 0.75, 0.15), 6, 140.0, 4.0)
	queue_free()
