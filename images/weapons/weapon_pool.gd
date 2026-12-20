class_name WeaponPool
extends Resource

# Danh sách loại đạn có thể rơi thành quà. Main và Boss dùng chung một pool.
@export var weapons: Array[WeaponType] = []

func pick() -> WeaponType:
	return weapons.pick_random()
