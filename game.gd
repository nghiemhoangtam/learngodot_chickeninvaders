extends Node

# Autoload `Game`: trạng thái chung giữa menu và màn chơi + khai báo phím.
var player_count = 1

func _ready():
	_add_action("p1_shoot", [_mouse(MOUSE_BUTTON_LEFT)])
	_add_action("p1_rocket", [_mouse(MOUSE_BUTTON_RIGHT)])
	_add_action("p2_left", [_key(KEY_LEFT)])
	_add_action("p2_right", [_key(KEY_RIGHT)])
	_add_action("p2_up", [_key(KEY_UP)])
	_add_action("p2_down", [_key(KEY_DOWN)])
	_add_action("p2_shoot", [_key(KEY_SPACE)])
	_add_action("p2_rocket", [_key(KEY_SHIFT)])

var level_health_scale = 1.0   # do Main đặt mỗi khi vào level (LevelData.health_scale)

# Chơi 2 người thì gà bền hơn một chút
func player_health_scale() -> float:
	return 1.0 if player_count == 1 else 1.6

# Hệ số máu gà thường: theo số người chơi và theo level
func health_scale() -> float:
	return player_health_scale() * level_health_scale

func _add_action(action: String, events: Array):
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for event in events:
		InputMap.action_add_event(action, event)

func _key(code: Key) -> InputEventKey:
	var e = InputEventKey.new()
	e.physical_keycode = code
	return e

func _mouse(button: MouseButton) -> InputEventMouseButton:
	var e = InputEventMouseButton.new()
	e.button_index = button
	return e
