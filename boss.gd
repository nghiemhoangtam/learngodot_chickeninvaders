extends Area2D

signal died   # phát SAU hiệu ứng chết (BossWave dựa vào đây để kết thúc wave)

const CHICK_SCENE = preload("res://chicken.tscn")
const CHICK_TYPE = preload("res://images/chickens/chick.tres")

@export var type: ChickenType
@export var egg_scene: PackedScene
@export var gift_scene: PackedScene
@export var gift_pool: WeaponPool
@export var drumstick_scene: PackedScene
@export var drumstick_texture: Texture2D
@export var explosion_scene: PackedScene
@export var hover_y = 150.0   # độ cao boss đứng sau khi vào màn

# BossWave gán trước add_child
var phases: Array[BossPhase] = []
var health_multiplier = 1.0
var drop_gifts = 2
var drop_drumsticks = 8
var home_x = 576.0
var sway = 300.0

var max_health = 1.0
var health = 1.0
var active = false      # false khi đang bay vào hoặc đang chết: không nhận sát thương, không bắn
var dying = false
var sway_angle = 0.0
var attack_cooldown = 1.0
var attacking = false   # đang bắn dở một loạt (chưa tính giờ nghỉ)
const MIN_REST = 1.6    # nghỉ tối thiểu (giây) giữa hai loạt
const REST_FACTOR = 1.4 # nhân attack_delay của pha để nhịp chậm hơn
var phase: BossPhase
var phase_index = -1
var minions: Array = []   # gà con đã triệu hồi (lọc bỏ con đã chết khi đếm)

func _ready():
	max_health = type.health * health_multiplier * Game.player_health_scale()   # boss không nhân hệ số level: chỉnh bằng health_multiplier
	health = max_health

	var sprite = $AnimatedSprite2D
	sprite.sprite_frames = type.build_frames()
	if sprite.sprite_frames:
		sprite.play("default")

	var circle = CircleShape2D.new()
	circle.radius = type.radius
	$CollisionShape2D.shape = circle

	if phases.is_empty():
		push_warning("Boss chưa có phase, dùng phase mặc định")
		phases = [BossPhase.new()]
	_update_phase()
	attack_cooldown = randf_range(1.0, 2.2)   # đặt sau _update_phase (hàm đó ép cooldown <= 0.8); nhiều boss thì loạt đầu lệch nhau

	# bay vào từ trên, xong mới đánh nhau
	var tween = create_tween()
	tween.tween_property(self, "position:y", hover_y, 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tween.finished
	active = true

func _physics_process(delta):
	if dying:
		return
	if active:
		sway_angle += phase.move_speed * delta
		position.x = home_x + sin(sway_angle) * sway
		if not attacking:
			attack_cooldown -= delta
			if attack_cooldown <= 0:
				_run_attack()
	# bồng bềnh nhẹ cho có sức sống
	$AnimatedSprite2D.position.y = sin(Time.get_ticks_msec() / 400.0) * 6.0

# Thanh máu trên đầu boss, vạch trắng đánh dấu ngưỡng đổi pha
func _draw():
	if dying or max_health <= 0.0:
		return
	var w = 220.0
	var h = 10.0
	var y = maxf(-type.radius - 26.0, 16.0 - hover_y)
	var rect = Rect2(-w / 2.0, y, w, h)
	draw_rect(rect.grow(2.0), Color(0, 0, 0, 0.7))
	var fraction = clampf(health / max_health, 0.0, 1.0)
	draw_rect(Rect2(rect.position, Vector2(w * fraction, h)), Color(0.9, 0.2, 0.2).lerp(Color(0.3, 0.9, 0.3), fraction))
	for i in range(1, phases.size()):
		var x = rect.position.x + w * phases[i].health_threshold
		draw_line(Vector2(x, y), Vector2(x, y + h), Color(1, 1, 1, 0.8), 2.0)

# Đánh xong cả loạt mới bắt đầu tính giờ nghỉ, để các loạt không dính vào nhau
func _run_attack():
	attacking = true
	await _attack()
	attacking = false
	attack_cooldown = maxf(phase.attack_delay * REST_FACTOR, MIN_REST) * randf_range(0.9, 1.2)   # mỗi boss lệch nhịp một chút

# Pha đang chạy: pha cuối cùng mà ngưỡng >= tỉ lệ máu hiện tại
func _update_phase():
	var fraction = health / max_health
	var index = 0
	for i in phases.size():
		if fraction <= phases[i].health_threshold:
			index = i
	if index != phase_index:
		phase_index = index
		phase = phases[index]
		attack_cooldown = min(attack_cooldown, 0.8)   # đổi pha thì ra đòn sớm một chút
		if index > 0:
			_flash_phase_change()

func _flash_phase_change():
	var sprite = $AnimatedSprite2D
	sprite.modulate = Color(2.0, 0.6, 0.6)
	create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.6)

func take_damage(amount, attacker = null):
	if not active or dying:
		return
	health -= amount
	queue_redraw()
	if health <= 0:
		if attacker and attacker.has_method("add_score"):
			attacker.add_score(roundi(type.score * health_multiplier))   # boss bền hơn thì điểm nhiều hơn
		_die()
		return
	_update_phase()
	Audio.play("chicken_hit")
	modulate = Color(1, 0.5, 0.5)
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.12)

# ---------- Tấn công ----------

func _attack():
	match phase.attack:
		BossPhase.Attack.FAN:
			await _attack_fan()
		BossPhase.Attack.AIMED:
			await _attack_aimed()
		BossPhase.Attack.SPRAY:
			await _attack_spray()
		BossPhase.Attack.SUMMON:
			await _attack_summon()

func _attack_fan():
	var n = max(phase.shots, 1)
	for i in n:
		var t = 0.0 if n == 1 else (float(i) / (n - 1) - 0.5)   # -0.5 .. 0.5
		var dir = Vector2.DOWN.rotated(deg_to_rad(phase.spread_degrees) * t)
		_spawn_egg(global_position, dir)

func _attack_aimed():
	var target = _nearest_player()
	for i in max(phase.shots, 1):
		var dir = Vector2.DOWN
		if target:
			dir = (target.global_position - global_position).normalized()
		dir = dir.rotated(randf_range(-0.06, 0.06) * i)   # loạt sau lệch dần cho khó né
		_spawn_egg(global_position, dir)
		await get_tree().create_timer(0.18, false).timeout   # `false`: dừng theo pause
		if dying:
			return

func _attack_spray():
	for i in max(phase.shots, 1):
		var dir = Vector2.DOWN.rotated(deg_to_rad(randf_range(-0.5, 0.5) * phase.spread_degrees))
		_spawn_egg(global_position, dir)
		await get_tree().create_timer(0.12, false).timeout
		if dying:
			return

# Triệu hồi gà con: bay xòe ra rồi lao về chỗ tàu đang đứng, lắc ngang cho khó bắn
func _attack_summon():
	minions = minions.filter(func(m): return is_instance_valid(m))
	var n = mini(maxi(phase.shots, 1), phase.max_minions - minions.size())
	if n <= 0:
		_attack_aimed()   # đủ gà con rồi: bắn nhắm tàu thay vì đứng yên
		return
	Audio.play("chicken_cluck", 0.1)
	var target = _nearest_player()
	var aim = Vector2.DOWN
	if target:
		aim = (target.global_position - global_position).normalized()
	var minion_type = phase.summon_type if phase.summon_type else CHICK_TYPE
	for i in n:
		var t = 0.0 if n == 1 else (float(i) / (n - 1) - 0.5)
		var chick = CHICK_SCENE.instantiate()
		chick.type = minion_type
		chick.coin_chance = 0.25       # gà con triệu hồi ít quà, tránh cày
		chick.drumstick_chance = 0.1
		chick.roast_chance = 0.0
		chick.free_flight = true
		chick.velocity = aim.rotated(deg_to_rad(maxf(phase.spread_degrees, 30.0)) * t) * phase.projectile_speed
		chick.weave = 60.0
		get_parent().add_child(chick)
		chick.global_position = global_position + Vector2(t * 120.0, 30.0)
		chick.scale = Vector2(0.2, 0.2)
		create_tween().tween_property(chick, "scale", Vector2.ONE, 0.3)
		minions.append(chick)

func _spawn_egg(at: Vector2, dir: Vector2):
	var egg = egg_scene.instantiate()
	egg.direction = dir
	egg.speed = phase.projectile_speed
	get_parent().add_child(egg)
	egg.global_position = at

func _nearest_player():
	var best = null
	for p in get_tree().get_nodes_in_group("players"):
		if p.dead:
			continue
		if best == null or p.global_position.distance_to(global_position) < best.global_position.distance_to(global_position):
			best = p
	return best

# ---------- Chết ----------

func _die():
	dying = true
	active = false
	for m in minions:
		if is_instance_valid(m):
			m.vanish()   # boss chết thì gà con biến mất theo
	set_deferred("monitorable", false)   # đạn không còn trúng
	var sprite = $AnimatedSprite2D

	# rung và nổ nhiều chỗ trong khoảng 1.6 giây
	var shake = create_tween()
	for i in 16:
		shake.tween_property(sprite, "position:x", randf_range(-10, 10), 0.1)
	for i in 6:
		_boom(Vector2(randf_range(-type.radius, type.radius), randf_range(-type.radius, type.radius)) * 0.8)
		await get_tree().create_timer(0.26, false).timeout

	get_tree().call_group("camera", "shake", 16.0, 0.6)
	_boom(Vector2.ZERO, 1.0)
	Audio.play("chicken_cluck", 0.1)
	_drop_loot()
	var fade = create_tween()
	fade.tween_property(self, "modulate:a", 0.0, 0.4)
	await fade.finished
	died.emit()
	queue_free()

func _boom(offset: Vector2, size = 0.45):
	Audio.play("rocket_explosion", 0.2)
	var explosion = explosion_scene.instantiate()
	explosion.monitoring = false   # chỉ để làm cảnh, không gây sát thương cho gà/boss khác
	explosion.scale = Vector2(size, size)
	explosion.position = global_position + offset
	get_parent().add_child(explosion)

func _drop_loot():
	var parent = get_parent()
	for i in drop_gifts:
		var gift = gift_scene.instantiate()
		gift.weapon = gift_pool.pick()
		gift.position = global_position + Vector2((i - (drop_gifts - 1) / 2.0) * 90.0, 0)
		parent.add_child(gift)
	for i in drop_drumsticks:
		var drumstick = drumstick_scene.instantiate()
		drumstick.value = 1
		drumstick.texture = drumstick_texture
		drumstick.position = global_position + Vector2(randf_range(-50, 50), randf_range(-20, 20))
		parent.add_child(drumstick)
