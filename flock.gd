extends Node2D

@export var chicken_scene: PackedScene
@export var row_types: Array[ChickenType]
@export var columns = 8
@export var spacing = Vector2(115, 100)
@export var speed = 100.0
@export var egg_scene: PackedScene
@export var egg_delay = 1.0   # trung bình mấy giây rơi một trứng

signal finished   # hết gà

var direction = 1   # 1: sang phải, -1: sang trái
var egg_cooldown = 1.0
var start_position = Vector2.ZERO
var alive = 0   # đếm gà còn sống (không dùng get_child_count vì queue_free trễ đến cuối frame)

func _ready():
	start_position = position
	spawn()

# Sinh cả đàn từ đầu. Gọi lại được để làm wave mới.
func spawn():
	position = start_position
	direction = 1
	egg_cooldown = 1.0
	alive = 0
	for row in row_types.size():
		for col in columns:
			var chicken = chicken_scene.instantiate()
			chicken.type = row_types[row]
			chicken.position = Vector2(col, row) * spacing
			chicken.died.connect(_on_chicken_died)
			add_child(chicken)
			alive += 1

func _on_chicken_died():
	alive -= 1
	if alive == 0:
		finished.emit()

func _physics_process(delta):
	position.x += speed * direction * delta

	var right_edge = get_viewport_rect().size.x - 50
	for chicken in get_children():
		if chicken.global_position.x > right_edge:
			direction = -1
		elif chicken.global_position.x < 50:
			direction = 1

	egg_cooldown -= delta
	if egg_cooldown <= 0:
		drop_egg()
		egg_cooldown = egg_delay * randf_range(0.5, 1.5)

func drop_egg():
	var chickens = get_children()
	if chickens.is_empty():
		return   # hết gà thì không còn trứng

	var egg = egg_scene.instantiate()
	get_parent().add_child(egg)
	egg.global_position = chickens.pick_random().global_position
