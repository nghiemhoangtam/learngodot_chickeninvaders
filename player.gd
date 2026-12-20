class_name Player
extends CharacterBody2D

enum Scheme { MOUSE, KEYBOARD }
@export var player_id = 1
@export var control: Scheme = Scheme.MOUSE
@export var ship_texture: Texture2D   # để trống thì dùng ảnh trong scene
@export var speed = 400.0
@export var mouse_speed = 1400.0   # tốc độ tối đa khi bám theo con trỏ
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
signal died   # hết mạng (phát sau khi tàu nổ xong)
signal score_changed(value)
signal coins_changed(value)

const DRUMSTICK_SCORE = 50    # điểm mỗi đùi nhỏ nhặt được
const COIN_SCORE = 10
const MAX_LEVEL_GIFT_SCORE = 500   # nhặt quà khi đã cấp tối đa
const RESPAWN_TIME = 1.0
var score = 0
var coins = 0
var hit_this_wave = false   # Main dùng để thưởng "không mất mạng trong wave"
var dead = false            # đang nổ / đã hết mạng: không điều khiển, không bị bắn trúng
var start_position = Vector2.ZERO

# --- Nâng cấp đạn (cấp và tiến độ thuộc về người chơi, dùng chung cho 3 loại đạn)
signal leveled_up(new_level)
const MAX_LEVEL = 10
const LEVELS_LOST_ON_DEATH = 1
const MAX_LIVES = 5
# gifts_per_level[i] = số quà cùng loại cần để lên từ cấp (i+1) lên cấp (i+2).
# Cấp nào không khai báo thì mặc định cần 1 quà.
@export var gifts_per_level: Array[int] = [1, 1, 1, 2, 2, 2, 3, 3, 3]
var level = 1
var gift_progress = 0
var firing_enabled = true   # tắt trong cảnh chuyển level

func _ready():
	add_to_group("players")   # boss tìm người chơi để nhắm
	leveled_up.connect(_on_leveled_up)
	collision_mask = 0   # hai tàu đi xuyên nhau; vẫn bị trứng/gà phát hiện nhờ layer của tàu
	if ship_texture:
		$Sprite2D.texture = ship_texture
	start_position = global_position

func is_active() -> bool:
	return not dead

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
	if dead:
		return
	if control == Scheme.MOUSE:
		var target = get_viewport().get_mouse_position()
		global_position = global_position.move_toward(target, mouse_speed * delta)
	else:
		velocity = Input.get_vector("p2_left", "p2_right", "p2_up", "p2_down") * speed
		move_and_slide()

	# Giữ tàu trong màn hình, không cần tường
	global_position = global_position.clamp(Vector2.ZERO, get_viewport_rect().size)

	cooldown -= delta
	var shoot_action = "p%d_shoot" % player_id
	var rocket_action = "p%d_rocket" % player_id
	if firing_enabled and Input.is_action_pressed(shoot_action) and cooldown <= 0:
		shoot()
		cooldown = current_stats().fire_delay
	if firing_enabled and Input.is_action_just_pressed(rocket_action) and rockets > 0:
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
		bullet.shooter = self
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
		return

	# cùng loại
	if level >= MAX_LEVEL:
		add_score(MAX_LEVEL_GIFT_SCORE)
		return

	gift_progress += 1
	if gift_progress >= gifts_needed():
		level += 1
		gift_progress = 0
		leveled_up.emit(level)
	# (chưa đủ quà thì chỉ tăng tiến độ)
	
func pick_drumstick(value):
	drumsticks += value
	while drumsticks >= DRUMSTICKS_PER_ROCKET:
		drumsticks -= DRUMSTICKS_PER_ROCKET
		rockets += 1
		rockets_changed.emit(rockets)
	drumsticks_changed.emit(drumsticks)
	add_score(DRUMSTICK_SCORE * value)
	Audio.play("pickup_drumstick" if value == 1 else "pickup_roast")

func pick_coin(value):
	coins += value
	coins_changed.emit(coins)
	add_score(COIN_SCORE * value)
	Audio.play("pickup_coin", 0.1)

func add_score(amount):
	score += amount
	score_changed.emit(score)

func add_life():
	if lives < MAX_LIVES:
		lives += 1
		lives_changed.emit(lives)

func take_damage():
	if invincible or dead:
		return

	lives -= 1
	lives_changed.emit(lives)
	hit_this_wave = true
	level = max(level - LEVELS_LOST_ON_DEATH, 1)
	gift_progress = 0
	Audio.play("player_hit")
	_explode()

	# Tàu nổ, biến mất một lúc rồi hồi sinh (hoặc hết mạng thì báo Game Over)
	dead = true
	$Sprite2D.visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	await get_tree().create_timer(RESPAWN_TIME, false).timeout

	if lives <= 0:
		visible = false
		died.emit()   # Main quyết định Game Over hay để người kia chơi tiếp
		return

	global_position = start_position
	$Sprite2D.visible = true
	$CollisionShape2D.set_deferred("disabled", false)
	dead = false

	# Nhấp nháy và bất tử trong 1.5 giây
	invincible = true
	var tween = create_tween().set_loops(5)
	tween.tween_property(self, "modulate:a", 0.2, 0.15)
	tween.tween_property(self, "modulate:a", 1.0, 0.15)
	await tween.finished
	modulate.a = 1.0
	invincible = false

func _explode():
	var parent = get_parent()
	Audio.play("rocket_explosion", 0.2)
	Fx.flash(parent, global_position, 90.0, Color(1.0, 0.8, 0.4))
	Fx.debris(parent, global_position, Color(0.7, 0.75, 0.85), 14, 260.0, 6.0)
	Fx.debris(parent, global_position, Color(1.0, 0.55, 0.15), 16, 320.0, 5.0, true)
	get_tree().call_group("camera", "shake", 10.0, 0.35)

func launch_rocket():
	rockets -= 1
	rockets_changed.emit(rockets)
	Audio.play("rocket_launch")
	var rocket = rocket_scene.instantiate()
	rocket.shooter = self
	get_parent().add_child(rocket)
	rocket.global_position = $Muzzle.global_position
