class_name WaveRunner
extends Node2D

# Node chạy wave tối giản: đếm các thứ cần chờ (boss...) và phát `finished` khi hết.
signal finished

var remaining = 0

# Chờ một signal (ví dụ boss.died). Gọi hết các watch() trước khi có thứ nào kịp kết thúc.
func watch(source: Signal):
	remaining += 1
	source.connect(_on_one_done, CONNECT_ONE_SHOT)

func _on_one_done():
	remaining -= 1
	if remaining == 0:
		finished.emit()
