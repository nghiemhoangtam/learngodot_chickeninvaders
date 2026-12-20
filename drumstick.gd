extends Area2D

@export var value = 1                  # 1 = đùi nhỏ, 3 = gà quay
@export var texture: Texture2D
@export var fall_gravity = 900.0
@export var bounce = 0.5               # giữ lại bao nhiêu vận tốc khi nảy
@export var friction = 0.4             # nhân thêm mỗi lần nảy, để lần 2 gần như hết nảy
@export var rest_time = 4.0            # nằm lại bao lâu thì biến mất
@export var min_bounce_speed = 40.0    # nảy yếu hơn mức này thì coi như nằm yên
@export var max_spin = 4.0             # tốc độ xoay tối đa (rad/giây) khi đang bay
@export var spin_damping = 0.5         # mỗi lần chạm đáy, xoay còn lại bấy nhiêu

var velocity = Vector2.ZERO
var resting = false
var rest_left = 0.0
var bounces = 0
var spin = 0.0

func _ready():
	$Sprite2D.texture = texture
	body_entered.connect(_on_body_entered)
	# bật lên ngẫu nhiên khi gà chết cho vui mắt
	velocity = Vector2(randf_range(-80, 80), randf_range(-200, -120))
	# chỉ đùi nhỏ xoay; gà quay nằm trên đĩa nên giữ thẳng
	if value == 1:
		spin = randf_range(-max_spin, max_spin)
		$Sprite2D.rotation = randf_range(0, TAU)

func _physics_process(delta):
	if resting:
		rest_left -= delta
		if rest_left <= 0:
			queue_free()
		return

	velocity.y += fall_gravity * delta
	position += velocity * delta
	$Sprite2D.rotation += spin * delta

	# chạm đáy màn hình
	var half_h = texture.get_height() * 0.5 if texture else 16.0
	var floor_y = get_viewport_rect().size.y - half_h
	if position.y >= floor_y and velocity.y > 0:
		position.y = floor_y
		bounces += 1
		velocity.y = -velocity.y * bounce
		velocity.x *= 0.7
		spin *= spin_damping   # chạm đất thì xoay chậm dần
		if bounces >= 2:
			velocity.y *= friction   # từ lần nảy thứ hai gần như không đáng kể
		if abs(velocity.y) < min_bounce_speed:
			velocity = Vector2.ZERO
			spin = 0.0
			resting = true
			rest_left = rest_time

	# giữ trong chiều ngang màn hình
	position.x = clamp(position.x, 20, get_viewport_rect().size.x - 20)

func _on_body_entered(body):
	if body.has_method("pick_drumstick"):
		body.pick_drumstick(value)
		queue_free()
