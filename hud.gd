extends CanvasLayer

@export var life_icon: Texture2D
@export var rocket_icon: Texture2D
@export var icon_size = 32
const MAX_ICONS = 3   # có từ 1 đến 3 thì hiện lặp icon, từ 4 trở lên gộp thành 1 icon kèm số

@onready var lives_row = $Margin/VBox/LivesRow
@onready var rockets_box = $Margin/VBox/RocketRow/Rockets
@onready var drum_bar = $Margin/VBox/RocketRow/DrumBar
@onready var message = $Message

func _ready():
	message.add_theme_font_size_override("font_size", 56)
	message.add_theme_color_override("font_color", Color(1.0, 0.95, 0.4))
	message.add_theme_color_override("font_outline_color", Color(0.1, 0.1, 0.3))
	message.add_theme_constant_override("outline_size", 10)
	message.hide()

# Nối HUD với người chơi và hiện giá trị ban đầu
func setup(player):
	player.lives_changed.connect(set_lives)
	player.rockets_changed.connect(set_rockets)
	player.drumsticks_changed.connect(set_drumsticks)
	drum_bar.max_value = player.DRUMSTICKS_PER_ROCKET
	set_lives(player.lives)
	set_rockets(player.rockets)
	set_drumsticks(player.drumsticks)

func set_lives(value):
	_fill_icons(lives_row, life_icon, value)

func set_rockets(value):
	_fill_icons(rockets_box, rocket_icon, value)

func set_drumsticks(value):
	drum_bar.value = value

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

func _fill_icons(box, texture, count):
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()
	if count <= 0:
		return

	var shown = count if count <= MAX_ICONS else 1
	for i in shown:
		box.add_child(_make_icon(texture))
	if count > MAX_ICONS:
		var label = Label.new()
		label.text = "x%d" % count
		label.add_theme_font_size_override("font_size", 24)
		box.add_child(label)

func _make_icon(texture):
	var icon = TextureRect.new()
	icon.texture = texture
	icon.custom_minimum_size = Vector2(icon_size, icon_size)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return icon
