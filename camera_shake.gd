extends Camera2D

# Rung màn hình: gọi bằng get_tree().call_group("camera", "shake", mạnh, thời_gian)
var strength = 0.0
var time_left = 0.0
var duration = 0.0

func _ready():
	add_to_group("camera")
	anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT

func shake(p_strength: float, p_duration: float):
	if p_strength >= strength * (time_left / max(duration, 0.001)):   # không ghi đè cú rung mạnh hơn đang chạy
		strength = p_strength
		duration = p_duration
		time_left = p_duration

func _process(delta):
	if time_left > 0.0:
		time_left -= delta
		var k = max(time_left / duration, 0.0)
		offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength * k
	elif offset != Vector2.ZERO:
		offset = Vector2.ZERO
