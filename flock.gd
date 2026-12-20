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
var dive_delay = 0.0   # trung bình mấy giây một con lao xuống (0: không lao)
var dive_cooldown = 5.0

var direction = 1   # 1: sang phải, -1: sang trái
var egg_cooldown = 1.0
var target_y = 0.0
var alive = 0   # đếm gà còn sống (không dùng get_child_count vì queue_free trễ đến cuối frame)
var done = false
var entry_left = 0.0   # còn bao lâu nữa gà mới vào hết đội hình (trong lúc đó chưa đi ngang, chưa thả trứng)
var entry_mode = 0
var screen = Vector2(1152, 648)
var max_divers = 1

# Gọi TRƯỚC add_child: chép cấu hình từ ChickenWave.
func setup(wave: ChickenWave, screen_size: Vector2):
	cells = wave.get_cells()
	speed = wave.speed
	egg_delay = wave.egg_delay
	descend_step = wave.descend_step
	descend_limit_y = wave.descend_limit_y
	dive_delay = wave.dive_delay
	if Game.player_count > 1:
		egg_delay *= 0.8   # 2 người: nhiều trứng hơn một chút
	target_y = wave.effective_start_y
	entry_mode = wave.entry
	max_divers = 1 if Game.player_count == 1 else 2
	position = Vector2(screen_size.x / 2.0, target_y)   # đàn đứng sẵn ở vị trí; từng con bay vào ô của mình
	screen = screen_size

func _ready():
	var ys = []
	var xs = []
	var lowest = 0.0
	for cell in cells:
		var y = roundi(cell[0].y)
		var x = roundi(cell[0].x)
		if not ys.has(y): ys.append(y)
		if not xs.has(x): xs.append(x)
		lowest = max(lowest, cell[0].y)
	ys.sort()
	xs.sort()
	var from_left = randf() < 0.5   # kiểu DIAGONAL: chọn góc trái hay phải

	for cell in cells:
		var p: Vector2 = cell[0]
		var chicken = CHICKEN_SCENE.instantiate()
		chicken.type = cell[1]
		chicken.position = p
		chicken.died.connect(_on_chicken_died)
		add_child(chicken)   # _ready của gà ghi nhớ ô `home` = p
		alive += 1

		var ri = ys.find(roundi(p.y))
		var ci = xs.find(roundi(p.x))
		var start = p
		var delay = 0.0
		var duration = 1.2
		match entry_mode:
			ChickenWave.Entry.DROP:
				start = Vector2(p.x, -80.0 - lowest + p.y - position.y)
				duration = 1.6
			ChickenWave.Entry.SIDES:
				var left = ri % 2 == 0
				var x = -100.0 - position.x if left else screen.x + 100.0 - position.x
				start = Vector2(x, p.y)
				delay = ri * 0.35 + (ci if left else xs.size() - 1 - ci) * 0.07
			ChickenWave.Entry.COLUMNS:
				start = Vector2(p.x, -100.0 - position.y)
				delay = ci * 0.15 + ri * 0.05
				duration = 1.0
			ChickenWave.Entry.DIAGONAL:
				start = p + Vector2(-900.0 if from_left else 900.0, -700.0)
				var diag = ci + ri if from_left else (xs.size() - 1 - ci) + ri
				delay = diag * 0.09
		chicken.position = start
		var tween = chicken.create_tween()
		tween.tween_property(chicken, "position", p, duration).set_delay(delay).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		entry_left = max(entry_left, delay + duration + 0.2)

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
	if entry_left > 0.0:
		entry_left -= delta
		return

	position.x += speed * direction * delta
	position.y = move_toward(position.y, target_y, descend_speed * delta)

	# Tìm mép trái/phải và hàng thấp nhất của những con còn sống
	var min_x = INF
	var max_x = -INF
	var max_y = -INF
	for chicken in get_children():
		if chicken.diving:
			continue   # gà đang lao không tính vào mép đàn
		min_x = min(min_x, chicken.global_position.x)
		max_x = max(max_x, chicken.global_position.x)
		max_y = max(max_y, chicken.global_position.y)

	var right_edge = get_viewport_rect().size.x - edge_margin
	if direction > 0 and max_x > right_edge:
		_turn(-1, max_y)
	elif direction < 0 and min_x < edge_margin:
		_turn(1, max_y)

	if dive_delay > 0.0:
		dive_cooldown -= delta
		if dive_cooldown <= 0:
			_start_random_dive()
			dive_cooldown = dive_delay * randf_range(0.6, 1.4)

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

func _start_random_dive():
	var ready_chickens = []
	var divers = 0
	for chicken in get_children():
		if chicken.diving:
			divers += 1
	if divers >= max_divers:
		return
	for chicken in get_children():
		if not chicken.diving and chicken.health > 0:
			ready_chickens.append(chicken)
	var targets = get_tree().get_nodes_in_group("players").filter(func(p): return not p.dead)
	if ready_chickens.is_empty() or targets.is_empty():
		return
	ready_chickens.pick_random().start_dive(targets.pick_random().global_position)

func drop_egg():
	var chickens = get_children()
	if chickens.is_empty():
		return   # hết gà thì không còn trứng

	var egg = EGG_SCENE.instantiate()
	get_parent().add_child(egg)
	egg.global_position = chickens.pick_random().global_position
