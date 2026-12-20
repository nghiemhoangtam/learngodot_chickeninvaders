class_name LevelManager
extends Node

# Chạy lần lượt từng level, từng wave. Không biết gì về người chơi hay nền;
# Main nghe signal để bật/tắt bắn, đổi nền, hiện màn thắng.
signal level_started(level, index)
signal transition_started(next_level)
signal transition_finished
signal all_levels_finished
signal wave_started(wave)
signal wave_cleared(wave)

@export var levels: Array[LevelData] = []

var hud
var world: Node   # nơi thêm các node wave (cảnh chính)

func setup(hud_node, world_node):
	hud = hud_node
	world = world_node

func start():
	for li in levels.size():
		var level = levels[li]

		if li > 0:
			# cảnh chuyển level: Main tắt bắn + cuộn nền nhanh trong lúc này
			transition_started.emit(level)
			await hud.show_message("Hành trình tiếp tục...\n%s" % level.name, 3.5)
		level_started.emit(level, li)   # Main đổi nền ở đây
		if li > 0:
			transition_finished.emit()
		else:
			await hud.show_message("Level 1\n%s" % level.name, 2.5)

		for wi in level.waves.size():
			var wave = level.waves[wi]
			var text = "Wave %d/%d" % [wi + 1, level.waves.size()]
			if wave.title != "":
				text += "\n" + wave.title
			await hud.show_message(text, 2.0)

			wave_started.emit(wave)
			var node = wave.start(world)
			await node.finished
			node.queue_free()
			wave_cleared.emit(wave)

			var is_boss = wave is BossWave
			await hud.show_message("Boss bị hạ!" if is_boss else "Wave hoàn thành!", 2.5)

	all_levels_finished.emit()
