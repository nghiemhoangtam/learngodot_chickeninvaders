extends CharacterBody2D

@export var speed = 400.0
@export var bullet_scene: PackedScene
var cooldown = 0.0
@export var lives = 3
var invincible = false
@export var weapon: WeaponType
@export var rocket_scene: PackedScene
@export var rockets = 3
const DRUMSTICKS_PER_ROCKET = 10
var drumsticks = 0   # tiến độ hiện tại, 0..9

# --- Báo ra ngoài cho HUD (chỉ phát khi giá trị đổi)
signal lives_changed(value)
signal rockets_changed(value)
signal drumsticks_changed(value)
signal died   # hết mạng

# --- Nâng cấp đạn (cấp và tiến độ thuộc về người chơi, dùng chung cho 3 loại đạn)
signal leveled_up(new_level)
const MAX_LEVEL = 10
const LEVELS_LOST_ON_DEATH = 2
# gifts_per_level[i] = số quà cùng loại cần để lên từ cấp (i+1) lên cấp (i+2).
# Cấp nào không khai báo thì mặc định cần 1 quà.
@export var gifts_per_level: Array[int] = []
var level = 1
var gift_progress = 0
var firing_enabled = true   # tắt trong cảnh chuyển level

func _ready():
	add_to_group("players")   # boss tìm người chơi để nhắm
	leveled_up.connect(_on_leveled_up)

# Hiệu ứng lên cấp đạn: tiếng, tàu nháy sáng và phồng nhẹ, chữ nổi bay lên
func _on_leveled_up(new_level):
	Audio.play("level_up", 0.0)

	var sprite = $Sprite2D
	sprite.modulate = Color(2.5, 2.5, 2.5)
	sprite.scale = Vector2(1.3, 1.3)
	var tween = create_tween().set_parallel(true)
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.4)
	tween.tween_property(sprite, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var label = Label.new()
	label.text = "MAX" if new_level >= MAX_LEVEL else "LEVEL %d" % new_level
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.4))
	label.add_theme_color_override("font_outline_color", Color(0.1, 0.1, 0.3))
	label.add_theme_constant_override("outline_size", 6)
	label.position = global_position + Vector2(-50, -70)
	get_parent().add_child(label)   # thêm vào cảnh chính để không nhấp nháy theo tàu
	var t2 = label.create_tween().set_parallel(true)
	t2.tween_property(label, "position:y", label.position.y - 60, 0.9)
	t2.tween_property(label, "modulate:a", 0.0, 0.9).set_delay(0.3)
	t2.chain().tween_callback(label.queue_free)

func _physics_process(delta):
	velocity = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down") * speed
	move_and_slide()

	# Giữ tàu trong màn hình, không cần tường
	global_position = global_position.clamp(Vector2.ZERO, get_viewport_rect().size)

	cooldown -= delta
	if firing_enabled and Input.is_action_pressed("shoot") and cooldown <= 0:
		shoot()
		cooldown = current_stats().fire_delay
	if firing_enabled and Input.is_action_just_pressed("rocket") and rockets > 0:
		launch_rocket()

# Dữ liệu cấp hiện tại. Loại đạn chưa khai báo `levels` thì dùng số gốc của WeaponType.
func current_stats() -> WeaponLevel:
	var stats = weapon.get_level(level)
	if stats == null:
		stats = WeaponLevel.new()
		stats.damage = weapon.damage
		stats.fire_delay = weapon.fire_delay
		stats.angles = weapon.angles
		stats.pierce = weapon.pierce
	return stats

func shoot():
	Audio.play(weapon.fire_sound)
	var stats = current_stats()
	for i in stats.angles.size():
		var angle = stats.angles[i]
		var offset = stats.offsets[i] if i < stats.offsets.size() else 0.0
		var bullet = bullet_scene.instantiate()
		bullet.weapon = weapon
		bullet.stats = stats
		bullet.rotation_degrees = angle
		get_parent().add_child(bullet)
		bullet.global_position = $Muzzle.global_position + Vector2(offset, 0)

func gifts_needed() -> int:
	var i = level - 1
	if i < gifts_per_level.size():
		return max(gifts_per_level[i], 1)
	return 1

func pick_weapon(new_weapon):
	if new_weapon != weapon:
		# khác loại: chỉ đổi súng, giữ nguyên cấp và tiến độ
		weapon = new_weapon
		print("Đổi súng: ", weapon.name, " (cấp ", level, ", tiến độ ", gift_progress, "/", gifts_needed(), ")")
		return

	# cùng loại
	if level >= MAX_LEVEL:
		print("Cấp tối đa, sẽ cộng điểm ở Giai đoạn 3")
		return

	gift_progress += 1
	if gift_progress >= gifts_needed():
		level += 1
		gift_progress = 0
		leveled_up.emit(level)
		print("Lên cấp ", level)
	else:
		print("Tiến độ ", gift_progress, "/", gifts_needed())
	
func pick_drumstick(value):
	drumsticks += value
	while drumsticks >= DRUMSTICKS_PER_ROCKET:
		drumsticks -= DRUMSTICKS_PER_ROCKET
		rockets += 1
		rockets_changed.emit(rockets)
	drumsticks_changed.emit(drumsticks)
	Audio.play("pickup_drumstick" if value == 1 else "pickup_roast")
	print("Đùi: ", drumsticks, "/", DRUMSTICKS_PER_ROCKET, ", tên lửa: ", rockets)

func take_damage():
	if invincible:
		return

	lives -= 1
	lives_changed.emit(lives)
	level = max(level - LEVELS_LOST_ON_DEATH, 1)
	gift_progress = 0
	Audio.play("player_hit")
	print("Còn ", lives, " mạng")

	if lives <= 0:
		died.emit()   # hết mạng: Main hiện màn Game Over
		return

	# Nhấp nháy và bất tử trong 1.5 giây
	invincible = true
	var tween = create_tween().set_loops(5)
	tween.tween_property(self, "modulate:a", 0.2, 0.15)
	tween.tween_property(self, "modulate:a", 1.0, 0.15)
	await tween.finished
	invincible = false
	
func launch_rocket():
	rockets -= 1
	rockets_changed.emit(rockets)
	Audio.play("rocket_launch")
	print("Còn ", rockets, " tên lửa")
	var rocket = rocket_scene.instantiate()
	get_parent().add_child(rocket)
	rocket.global_position = $Muzzle.global_position
