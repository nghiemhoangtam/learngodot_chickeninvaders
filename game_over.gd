extends CanvasLayer

@onready var restart_button = $Center/VBox/RestartButton
@onready var menu_button = $Center/VBox/MenuButton
var opened = false

func _ready():
	hide()
	restart_button.pressed.connect(_on_restart_pressed)
	menu_button.pressed.connect(_on_menu_pressed)

# players: danh sách Player để hiện điểm và lưu high score
func open(victory = false, players = []):
	if opened:
		return
	opened = true
	$Center/VBox/Title.text = "CHIẾN THẮNG!" if victory else "GAME OVER"

	var lines = []
	var record = false
	var best_before = Scores.best()
	for p in players:
		lines.append("Người %d: %d điểm" % [p.player_id, p.score] if players.size() > 1 else "Điểm: %d" % p.score)
		if p.score > best_before:
			record = true
	for p in players:
		Scores.submit(p.score)
	$Center/VBox/Scores.text = "\n".join(lines)
	$Center/VBox/Best.text = ("KỶ LỤC MỚI! " if record else "Điểm cao nhất: ") + str(Scores.best())

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	show()
	get_tree().paused = true
	# Chờ một chút mới cho nút nhận phím, để không bấm nhầm Space khi đang bắn dở
	await get_tree().create_timer(0.6).timeout   # timer mặc định vẫn chạy khi pause
	restart_button.grab_focus()

func _on_restart_pressed():
	get_tree().paused = false   # quên dòng này thì game load lại nhưng đứng im
	get_tree().reload_current_scene()

func _on_menu_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main_menu.tscn")
