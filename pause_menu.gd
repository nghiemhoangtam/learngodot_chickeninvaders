extends CanvasLayer

# Esc để tạm dừng. Node này có process_mode Always nên vẫn nhận phím khi game đang pause.
func _ready():
	hide()
	$Center/VBox/Resume.pressed.connect(_set_paused.bind(false))
	$Center/VBox/Restart.pressed.connect(_restart)
	$Center/VBox/Menu.pressed.connect(_to_menu)

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		# đang Game Over thì không pause (Game Over đã tự pause cây)
		if not visible and get_tree().paused:
			return
		_set_paused(not visible)
		get_viewport().set_input_as_handled()

func _set_paused(value):
	visible = value
	get_tree().paused = value
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_HIDDEN
	if value:
		$Center/VBox/Resume.grab_focus()

func _restart():
	get_tree().paused = false
	get_tree().reload_current_scene()

func _to_menu():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main_menu.tscn")
