extends Area2D

signal died   # gà vừa chết (Flock dùng để đếm gà còn sống)

@export var type: ChickenType
@export var drumstick_scene: PackedScene
@export var coin_scene: PackedScene = preload("res://coin.tscn")
@export_range(0.0, 1.0) var coin_chance = 0.7
@export var coin_min = 3
@export var coin_max = 7
@export var drumstick_texture: Texture2D
@export var roast_texture: Texture2D
@export_range(0.0, 1.0) var drumstick_chance = 0.5
@export_range(0.0, 1.0) var roast_chance = 0.05
var health = 1
var time = 0.0
var phase =0.0

# Gà lao xuống tàu rồi quay về ô cũ trong đàn (Flock bỏ qua gà đang lao khi tìm mép)
enum Dive { NONE, WINDUP, GOING, RETURNING }
var dive_state = Dive.NONE
var diving: bool:
	get: return dive_state != Dive.NONE
var dive_time = 0.0
var dive_start: Vector2
var dive_mid: Vector2
var dive_end: Vector2
var return_from: Vector2
const WINDUP_TIME = 0.8       # rung lắc báo trước khi lao
const DIVE_DURATION = 3.6     # lao chậm, đủ thời gian né
const RETURN_DURATION = 2.0

func _ready():
	health = max(1, roundi(type.health * Game.health_scale()))
	body_entered.connect(_on_body_entered)
	#$Sprite2D.texture = type.texture
	var sprite = $AnimatedSprite2D
	if type.frames.is_empty():
		sprite.sprite_frames = null   # không có khung hình, bỏ qua
		push_warning("Gà '%s' chưa có frames" % type.name)
	else:
		# Tạo bộ hoạt ảnh từ các khung hình của loại gà này
		var sprite_frames = SpriteFrames.new()
		sprite_frames.set_animation_speed("default", 8.0)   # 8 khung mỗi giây
		for tex in type.frames:
			sprite_frames.add_frame("default", tex)

		sprite.sprite_frames = sprite_frames
		sprite.play("default")
		sprite.frame = randi() % type.frames.size()   # mỗi con bắt đầu ở khung khác nhau
		sprite.speed_scale = randf_range(0.8, 1.2)

	var circle = CircleShape2D.new()
	circle.radius = type.radius
	$CollisionShape2D.shape = circle
	
	 # MỚI: lệch nhịp theo vị trí trong đàn, cả đàn sẽ gợn sóng
	phase = position.x * 0.01 + position.y * 0.02
	home = position
	
func _process(delta):
		time += delta
		_update_dive(delta)
		if free_flight:
			_update_flight(delta)
		var sprite = $AnimatedSprite2D

		# Chỉ còn nhấp nhô nhẹ và nghiêng, phần vỗ cánh đã do khung hình đảm nhận
		sprite.position.y = sin(time * 3.0 + phase) * 4.0
		sprite.rotation = sin(time * 4.0 + phase) * 0.05

func take_damage(amount, attacker = null):
	if health <= 0:
		return   # đã chết rồi, bỏ qua

	health -= amount
	if health <= 0:
		if attacker and attacker.has_method("add_score"):
			attacker.add_score(type.score)
		Audio.play("chicken_cluck", 0.15)
		_death_effect()
		drop_loot()
		died.emit()
		queue_free()
	else:
		Audio.play("chicken_hit")
		modulate = Color(1, 0.4, 0.4)
		create_tween().tween_property(self, "modulate", Color.WHITE, 0.15)


# Lông bay tung tóe (hạt dùng chung từ Fx)
func _death_effect():
	var parent = get_tree().current_scene
	Fx.debris(parent, global_position, Color(1, 1, 1), 10, 220.0, 5.0)
	Fx.debris(parent, global_position, Color(1.0, 0.85, 0.3), 5, 160.0, 4.0)

func _on_body_entered(body):
	# gà chạm tàu: tàu mất mạng, gà không sao
	if body.has_method("take_damage"):
		body.take_damage()

# ---------- Lao xuống ----------

func start_dive(target: Vector2):
	if diving or health <= 0:
		return
	dive_state = Dive.WINDUP
	dive_time = 0.0
	dive_start = global_position
	var screen = get_viewport_rect().size
	dive_end = Vector2(clamp(target.x + randf_range(-250, 250), 40, screen.x - 40), screen.y + 60)
	var side = 1.0 if randf() < 0.5 else -1.0
	dive_mid = Vector2((dive_start.x + target.x) / 2.0 + side * 260.0, (dive_start.y + target.y) / 2.0)

func _update_dive(delta):
	if dive_state == Dive.NONE:
		return
	dive_time += delta
	if dive_state == Dive.WINDUP:
		# đứng yên run lên và chớp đỏ để người chơi kịp thấy
		global_position = dive_start + Vector2(sin(dive_time * 60.0) * 4.0, 0)
		modulate = Color(1.0, 0.5, 0.5) if int(dive_time * 12.0) % 2 == 0 else Color.WHITE
		if dive_time >= WINDUP_TIME:
			modulate = Color.WHITE
			dive_state = Dive.GOING
			dive_time = 0.0
	elif dive_state == Dive.GOING:
		var t = min(dive_time / DIVE_DURATION, 1.0)
		global_position = dive_start.lerp(dive_mid, t).lerp(dive_mid.lerp(dive_end, t), t)
		if t >= 1.0:
			# ra khỏi đáy màn hình: xuất hiện lại phía trên rồi bay về ô của mình
			dive_state = Dive.RETURNING
			dive_time = 0.0
			return_from = Vector2(get_parent().to_global(position).x, -60.0)
			global_position = return_from
	else:
		var t = min(dive_time / RETURN_DURATION, 1.0)
		var home_global = get_parent().to_global(home)
		global_position = return_from.lerp(home_global, ease(t, 0.5))
		if t >= 1.0:
			dive_state = Dive.NONE
			position = home

# Gà bay tự do (do boss triệu hồi): không thuộc đàn, bay thẳng theo velocity có lắc ngang, ra khỏi màn thì biến mất
var free_flight = false
var velocity = Vector2.ZERO
var weave = 0.0   # biên độ lắc ngang (px/giây)
var flight_time = 0.0

func _update_flight(delta):
	flight_time += delta
	var side = velocity.orthogonal().normalized()
	position += (velocity + side * cos(flight_time * 4.0 + phase) * weave) * delta
	var screen = get_viewport_rect().size
	if position.y > screen.y + 60 or position.x < -120 or position.x > screen.x + 120:
		queue_free()

# Biến mất (boss chết kéo theo gà con): có lông bay nhưng không rơi quà, không tính điểm
func vanish():
	if health <= 0:
		return
	health = 0
	_death_effect()
	died.emit()
	queue_free()

var home = Vector2.ZERO   # ô trong đàn (vị trí cục bộ)

func drop_loot():
	if randf() < coin_chance:
		for i in randi_range(coin_min, coin_max):
			var coin = coin_scene.instantiate()
			coin.position = global_position + Vector2(randf_range(-30, 30), randf_range(-20, 20))
			get_tree().current_scene.add_child(coin)

	var r = randf()
	var value = 0
	var tex: Texture2D
	if r < roast_chance:
		value = 3
		tex = roast_texture
	elif r < roast_chance + drumstick_chance:
		value = 1
		tex = drumstick_texture
	else:
		return

	var drop = drumstick_scene.instantiate()
	drop.value = value
	drop.texture = tex
	drop.position = global_position
	# thêm vào cảnh chính, không thêm vào Flock để đùi không bị cuốn theo đàn
	get_tree().current_scene.add_child(drop)
