class_name LevelData
extends Resource

@export var name = ""                          # tên hành tinh/chặng, hiện khi vào level
@export var background_tint = Color.WHITE      # đổi màu nền cho từng level
@export var waves: Array[WaveData] = []        # cuối danh sách thường là BossWave
