extends Control

# Bảng xếp hạng: top 10 điểm đã lưu trong Scores (user://scores.json)
const SHOWN = 10

func _ready():
	var lines = []
	for i in min(SHOWN, Scores.entries.size()):
		var e = Scores.entries[i]
		lines.append("%2d.  %8d    %s" % [i + 1, e["score"], e["date"]])
	$Center/VBox/List.text = "\n".join(lines) if not lines.is_empty() else "Chưa có điểm nào"
	$Center/VBox/Back.pressed.connect(func(): get_tree().change_scene_to_file("res://main_menu.tscn"))
	$Center/VBox/Back.grab_focus()
