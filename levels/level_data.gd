class_name LevelData
extends Resource

@export var name = ""                          # tên hành tinh/chặng, hiện khi vào level
@export var health_scale = 1.0              # nhân máu gà thường và thiên thạch khổng lồ của level (boss chỉnh bằng health_multiplier)
@export var background_tint = Color.WHITE      # đổi màu nền cho từng level
@export var waves: Array[WaveData] = []        # cuối danh sách thường là BossWave
