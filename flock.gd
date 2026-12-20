class_name Flock
extends Node2D

const CHICKEN_SCENE = preload("res://chicken.tscn")
const EGG_SCENE = preload("res://egg.tscn")

signal finished   # hết gà

var cells: Array = []             # [vị trí, ChickenType] của từng con
var speed = 100.0
var egg_delay = 1.0
var descend_step = 0.0
var descend_limit_y = 430.0
var descend_speed = 160.0
var edge_margin = 50.0

var direction = 1   # 1: sang phải, -1: sang trái
var egg_cooldown = 1.0
var target_y = 0.0
var alive = 0   # đếm gà còn sống (không dùng get_child_count vì queue_free trễ đến cuối frame)
var done = false
var entering = true   # đang bay từ trên màn hình xuống vị trí; chưa đi ngang, chưa thả trứng

# Gọi TRƯỚC add_child: chép cấu hình từ ChickenWave.
func setup(wave: ChickenWave, screen_size: Vector2):
	cells = wave.get_cells()
	speed = wave.speed
	egg_delay = wave.egg_delay
	descend_step = wave.descend_step
	descend_limit_y = wave.descend_limit_y
	target_y = wave.start_y
	# bắt đầu phía trên màn hình sao cho hàng thấp nhất cũng nằm ngoài khung nhìn
	var lowest = 0.0
	for cell in cells:
		lowest = max(lowest, cell[0].y)
	position = Vector2(screen_size.x / 2.0, -80.0 - lowest)

func _ready():
	for cell in cells:
		var chicken = CHICKEN_SCENE.instantiate()
		chicken.type = cell[1]
		chicken.position = cell[0]
		chicken.died.connect(_on_chicken_died)
		add_child(chicken)
		alive += 1
	if alive == 0:
		push_warning("Flock không có con gà nào")
		_finish.call_deferred()

func _on_chicken_died():
	alive -= 1
	if alive == 0:
		_finish()

func _finish():
	if done:
		return
	done = true
	set_physics_process(false)
	finished.emit()

func _physics_process(delta):
	if entering:
		# bay xuống, chậm dần khi gần tới nơi
		var remaining = target_y - position.y
		position.y += min(max(remaining * 2.0, 70.0) * delta, remaining)
		if target_y - position.y < 0.5:
			position.y = target_y
			entering = false
		return

	position.x += speed * direction * delta
	position.y = move_toward(position.y, target_y, descend_speed * delta)

	# Tìm mép trái/phải và hàng thấp nhất của những con còn sống
	var min_x = INF
	var max_x = -INF
	var max_y = -INF
	for chicken in get_children():
		min_x = min(min_x, chicken.global_position.x)
		max_x = max(max_x, chicken.global_position.x)
		max_y = max(max_y, chicken.global_position.y)

	var right_edge = get_viewport_rect().size.x - edge_margin
	if direction > 0 and max_x > right_edge:
		_turn(-1, max_y)
	elif direction < 0 and min_x < edge_margin:
		_turn(1, max_y)

	egg_cooldown -= delta
	if egg_cooldown <= 0:
		drop_egg()
		egg_cooldown = egg_delay * randf_range(0.5, 1.5)

# Quay đầu ở mép; nếu còn chỗ thì tiến xuống một nấc
func _turn(new_direction, lowest_y):
	direction = new_direction
	if descend_step <= 0.0:
		return
	var pending = target_y - position.y   # phần chưa xuống xong của nấc trước
	if lowest_y + pending + descend_step <= descend_limit_y:
		target_y += descend_step

func drop_egg():
	var chickens = get_children()
	if chickens.is_empty():
		return   # hết gà thì không còn trứng

	var egg = EGG_SCENE.instantiate()
	get_parent().add_child(egg)
	egg.global_position = chickens.pick_random().global_position
