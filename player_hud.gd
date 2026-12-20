class_name PlayerHud
extends MarginContainer

# Bảng thông tin của một người chơi: mạng, tên lửa, thanh đùi gà, điểm, xu.
# Dựng hoàn toàn bằng code; HUD đặt nó ở góc trái hoặc phải.
const MAX_ICONS = 3   # có từ 1 đến 3 thì hiện lặp icon, từ 4 trở lên gộp thành 1 icon kèm số

var life_icon: Texture2D
var rocket_icon: Texture2D
var icon_size = 32
var on_right = false

var lives_row: HBoxContainer
var rockets_box: HBoxContainer
var drum_bar: ProgressBar
var score_label: Label
var coins_label: Label

func build(player, p_life_icon, p_rocket_icon, p_on_right):
	life_icon = p_life_icon
	rocket_icon = p_rocket_icon
	on_right = p_on_right
	for side in ["left", "top", "right", "bottom"]:
		add_theme_constant_override("margin_" + side, 16)

	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	add_child(box)
	var align = BoxContainer.ALIGNMENT_END if on_right else BoxContainer.ALIGNMENT_BEGIN

	score_label = _label(30)
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if on_right else HORIZONTAL_ALIGNMENT_LEFT
	box.add_child(score_label)

	lives_row = HBoxContainer.new()
	lives_row.alignment = align
	box.add_child(lives_row)

	var rocket_row = HBoxContainer.new()
	rocket_row.alignment = align
	rocket_row.add_theme_constant_override("separation", 12)
	rockets_box = HBoxContainer.new()
	drum_bar = ProgressBar.new()
	drum_bar.custom_minimum_size = Vector2(120, 16)
	drum_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	drum_bar.show_percentage = false
	drum_bar.max_value = player.DRUMSTICKS_PER_ROCKET
	rocket_row.add_child(rockets_box)
	rocket_row.add_child(drum_bar)
	box.add_child(rocket_row)

	coins_label = _label(22)
	coins_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.25))
	coins_label.horizontal_alignment = score_label.horizontal_alignment
	box.add_child(coins_label)

	player.lives_changed.connect(set_lives)
	player.rockets_changed.connect(set_rockets)
	player.drumsticks_changed.connect(func(v): drum_bar.value = v)
	player.score_changed.connect(set_score)
	player.coins_changed.connect(set_coins)
	set_lives(player.lives)
	set_rockets(player.rockets)
	drum_bar.value = player.drumsticks
	set_score(player.score)
	set_coins(player.coins)

func set_lives(value):
	_fill_icons(lives_row, life_icon, value)

func set_rockets(value):
	_fill_icons(rockets_box, rocket_icon, value)

func set_score(value):
	score_label.text = "%d" % value

func set_coins(value):
	coins_label.text = "● x%d" % value

func fade_out():
	modulate.a = 0.4   # người chơi đã hết mạng

func _label(size) -> Label:
	var label = Label.new()
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_outline_color", Color(0.1, 0.1, 0.3))
	label.add_theme_constant_override("outline_size", 6)
	return label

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
