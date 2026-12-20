class_name ChickenWave
extends WaveData

enum Formation {
	GRID,      # lưới chữ nhật: row_types.size() hàng x columns cột
	STAGGER,   # như lưới nhưng hàng lẻ lệch nửa ô (xếp gạch)
	V,         # chữ V mũi chúc xuống: row_types.size() là độ sâu (columns bị bỏ qua)
	DIAMOND,   # hình thoi: columns là bề rộng lớn nhất
	PYRAMID,   # hình tháp: hàng trên hẹp, hàng dưới rộng, tối đa columns con
}

@export var formation: Formation = Formation.GRID
@export var row_types: Array[ChickenType]   # loại gà của từng hàng, từ trên xuống
@export var columns = 8
@export var spacing = Vector2(115, 100)
@export var speed = 100.0          # tốc độ đi ngang
@export var egg_delay = 1.0        # trung bình mấy giây rơi một trứng
@export var descend_step = 0.0     # tiến xuống bao nhiêu pixel mỗi lần quay đầu (0: không xuống)
@export var descend_limit_y = 430.0   # hàng gà thấp nhất không được xuống quá y này
@export var start_y = 120.0

func start(parent: Node) -> Node:
	var flock = Flock.new()
	flock.setup(self, parent.get_viewport_rect().size)
	parent.add_child(flock)
	return flock

# Trả về danh sách ô: mỗi phần tử là [vị trí so với tâm đàn, loại gà]
func get_cells() -> Array:
	var cells = []
	var n = row_types.size()
	match formation:
		Formation.GRID:
			for r in n:
				for c in columns:
					cells.append([Vector2((c - (columns - 1) / 2.0) * spacing.x, r * spacing.y), row_types[r]])
		Formation.STAGGER:
			for r in n:
				# hàng lẻ ít hơn một con; căn giữa nên tự lệch nửa ô so với hàng chẵn
				var count = columns - (r % 2)
				for c in count:
					cells.append([Vector2((c - (count - 1) / 2.0) * spacing.x, r * spacing.y), row_types[r]])
		Formation.V:
			for r in n:
				var half = n - 1 - r   # hàng trên cùng xòe rộng nhất, hàng cuối là mũi
				cells.append([Vector2(-half * spacing.x * 0.6, r * spacing.y), row_types[r]])
				if half > 0:
					cells.append([Vector2(half * spacing.x * 0.6, r * spacing.y), row_types[r]])
		Formation.DIAMOND:
			var mid = (n - 1) / 2.0
			for r in n:
				var width = maxi(1, roundi(columns * (1.0 - abs(r - mid) / (mid + 1.0))))
				for c in width:
					cells.append([Vector2((c - (width - 1) / 2.0) * spacing.x, r * spacing.y), row_types[r]])
		Formation.PYRAMID:
			for r in n:
				var width = mini(columns, 2 * r + 1)
				for c in width:
					cells.append([Vector2((c - (width - 1) / 2.0) * spacing.x, r * spacing.y), row_types[r]])
	return cells
