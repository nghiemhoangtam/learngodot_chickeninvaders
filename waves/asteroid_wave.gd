class_name AsteroidWave
extends WaveData

enum Direction {
	DOWN,    # rơi thẳng xuống (hơi lệch ngẫu nhiên)
	LEFT,    # rơi chéo sang trái
	RIGHT,   # rơi chéo sang phải
	MIXED,   # mỗi viên chọn ngẫu nhiên một trong ba hướng trên
}

@export var direction: Direction = Direction.DOWN
@export var count = 12                       # tổng số thiên thạch
@export var interval = 0.7                   # trung bình mấy giây một cục
@export var fire_chance = 0.0                # 0: toàn thiên thạch thường, 1: toàn thiên thạch lửa
@export var speed_range = Vector2(180, 300)  # tốc độ rơi (nhỏ nhất, lớn nhất)
@export var radius_range = Vector2(26, 52)   # kích cỡ

func start(parent: Node) -> Node:
	var field = AsteroidField.new()
	field.setup(self)
	parent.add_child(field)
	return field
