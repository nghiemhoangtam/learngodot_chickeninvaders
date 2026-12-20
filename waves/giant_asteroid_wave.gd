class_name GiantAsteroidWave
extends WaveData

# Thiên thạch khổng lồ: bắn vỡ thành vài mảnh nhỏ hơn, mảnh lại vỡ tiếp cho đến khi nhỏ hơn min_radius.
# Chúng nảy trong màn hình và không bao giờ bay ra ngoài; wave hết khi phá sạch mọi mảnh.
@export var count = 1                  # số thiên thạch khổng lồ xuất hiện cùng lúc
@export var radius = 110.0
@export var min_radius = 30.0          # mảnh nhỏ hơn mức này thì không vỡ nữa
@export var child_scale = 0.6          # bán kính mảnh con = cha * hệ số này
@export var split_count = Vector2i(2, 3)   # số mảnh mỗi lần vỡ (nhỏ nhất, lớn nhất)
@export var health_scale = 1.0         # nhân máu (còn nhân thêm LevelData.health_scale): 1.0 ≈ 61 máu cho cục 110 (laser cấp 10 bắn 5 máu/viên)
@export var speed = 160.0

func start(parent: Node) -> Node:
	var field = GiantAsteroidField.new()
	field.setup(self)
	parent.add_child(field)
	return field
