extends Sprite2D

# Nền cuộn dọc vô tận. Cuộn nhanh khi chuyển level.
@export var normal_speed = 40.0
@export var fast_speed = 900.0

var speed = 40.0
var target_speed = 40.0
var offset_y = 0.0

func _ready():
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	region_enabled = true
	speed = normal_speed
	target_speed = normal_speed

func set_fast(fast: bool):
	target_speed = fast_speed if fast else normal_speed

func _process(delta):
	speed = move_toward(speed, target_speed, 1200.0 * delta)   # tăng/giảm tốc mượt
	offset_y = fposmod(offset_y - speed * delta, texture.get_height())
	var size = get_viewport_rect().size
	region_rect = Rect2(0, offset_y, size.x, size.y)
