extends CanvasLayer

@export var life_icon: Texture2D
@export var rocket_icon: Texture2D
@export var life_icon_p2: Texture2D

@onready var message = $Message
var panels = {}   # player -> PlayerHud

func _ready():
	message.add_theme_font_size_override("font_size", 56)
	message.add_theme_color_override("font_color", Color(1.0, 0.95, 0.4))
	message.add_theme_color_override("font_outline_color", Color(0.1, 0.1, 0.3))
	message.add_theme_constant_override("outline_size", 10)
	message.hide()

# Thêm bảng cho một người chơi: người 1 góc trên trái, người 2 góc trên phải
func add_player(player):
	var panel = PlayerHud.new()
	var on_right = player.player_id == 2
	panel.build(player, life_icon_p2 if on_right and life_icon_p2 else life_icon, rocket_icon, on_right)
	add_child(panel)
	if on_right:
		panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE)
		panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	panels[player] = panel

func player_out(player):
	if panels.has(player):
		panels[player].fade_out()

# Hiện chữ giữa màn hình rồi mờ dần; dùng `await` để chờ hiện xong
func show_message(text, duration = 2.0):
	message.text = text
	message.modulate.a = 0.0
	message.show()
	var tween = create_tween()
	tween.tween_property(message, "modulate:a", 1.0, 0.3)
	tween.tween_interval(max(duration - 0.6, 0.0))
	tween.tween_property(message, "modulate:a", 0.0, 0.3)
	await tween.finished
	message.hide()
