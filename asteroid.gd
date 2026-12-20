class_name Asteroid
extends Area2D

# Thiên thạch: thường (bắn vỡ được) hoặc lửa (không vỡ, đạn xuyên cũng bị chặn).
# Hình đá được vẽ sẵn vào một texture khi sinh ra: viền gồ ghề, đổ bóng một phía, hố va chạm.
signal gone   # biến mất vì bất kỳ lý do nào
signal child_spawned(child)   # sinh ra mảnh con khi vỡ (field dựa vào đây để đếm số còn sống)

var fire = false
var radius = 40.0
var speed = 220.0
var drift = 0.0
var health = 3
var spin = 0.0
var removed = false

# Thiên thạch khổng lồ: vỡ thành các mảnh nhỏ hơn và nảy trong màn hình, không bao giờ bay ra ngoài
var splits = false
var bounce = false
var split_count = 2        # số mảnh khi vỡ
var min_radius = 30.0      # mảnh có bán kính nhỏ hơn mức này thì không vỡ tiếp nữa
var health_scale = 1.0     # hệ số nhân máu (mảnh con kế thừa)
var child_scale = 0.6      # bán kính mảnh con = bán kính cha * hệ số này
var velocity = Vector2.ZERO
var entered = false        # đã vào hẳn trong màn hình (để không nảy ngược ở mép trên lúc mới xuất hiện)
var sprite: Sprite2D

func _ready():
	add_to_group("asteroids")
	if fire:
		add_to_group("indestructible")
	# máu tăng nhanh hơn bán kính (mũ 1.8): bán kính gấp đôi thì máu gấp ~3,5 lần.
	# Mốc: mảnh nhỏ nhất của thiên thạch khổng lồ (bán kính ~40) có 10 máu
	health = maxi(1, roundi(pow(radius / 11.1, 1.8) * health_scale))
	spin = randf_range(-0.8, 0.8)
	velocity = Vector2(drift, speed)

	sprite = Sprite2D.new()
	sprite.texture = _make_texture()
	sprite.rotation = randf_range(0, TAU)
	add_child(sprite)

	var shape = CollisionShape2D.new()
	var circle = CircleShape2D.new()
	circle.radius = radius * 0.85
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)

	if fire:
		add_child(_make_flame())

func _physics_process(delta):
	position += velocity * delta
	sprite.rotation += spin * delta
	sprite.modulate = sprite.modulate.lerp(Color.WHITE, min(delta * 10.0, 1.0))

	var size = get_viewport_rect().size
	if bounce:
		_bounce_off_edges(size)
		return
	if position.y > size.y + radius + 40 or position.x < -radius - 100 or position.x > size.x + radius + 100:
		_remove()

# Nảy lại ở bốn mép màn hình
func _bounce_off_edges(size: Vector2):
	if position.y >= radius:
		entered = true
	if position.x < radius:
		position.x = radius
		velocity.x = absf(velocity.x)
	elif position.x > size.x - radius:
		position.x = size.x - radius
		velocity.x = -absf(velocity.x)
	if entered and position.y < radius:
		position.y = radius
		velocity.y = absf(velocity.y)
	elif position.y > size.y - radius:
		position.y = size.y - radius
		velocity.y = -absf(velocity.y)

# ---------- Hình dáng ----------

func _make_texture() -> ImageTexture:
	var size = int(radius * 2.5)
	var img = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center = Vector2(size, size) / 2.0

	# viền gồ ghề: bán kính dao động theo vài sóng sin
	var lobes = []
	for i in 3:
		lobes.append([randf_range(0.04, 0.10), randi_range(2, 6), randf_range(0, TAU)])

	var grain = FastNoiseLite.new()   # vân đá
	grain.seed = randi()
	grain.frequency = 0.09
	grain.fractal_octaves = 3
	var cracks = FastNoiseLite.new()   # đường nứt dung nham (thiên thạch lửa)
	cracks.seed = randi()
	cracks.frequency = 0.05

	var craters = []
	for i in randi_range(4, 7):
		var a = randf_range(0, TAU)
		var d = radius * randf_range(0.0, 0.65)
		craters.append([Vector2.RIGHT.rotated(a) * d, radius * randf_range(0.1, 0.26)])

	var light2 = Vector2(-0.55, -0.7).normalized()
	var light = Vector3(light2.x, light2.y, 0.55).normalized()
	var base = Color(0.26, 0.17, 0.15) if fire else Color(0.55, 0.5, 0.45)

	for y in size:
		for x in size:
			var p = Vector2(x, y) - center
			var ang = p.angle()
			var edge = radius
			for l in lobes:
				edge += radius * l[0] * sin(l[1] * ang + l[2])
			var dist = p.length()
			var alpha = clampf(edge - dist, 0.0, 1.0)   # 1 pixel mềm cho viền đỡ răng cưa
			if alpha <= 0.0:
				continue

			# pháp tuyến như một quả cầu, cộng thêm gồ ghề của vân đá
			var n2 = p / edge
			var z = sqrt(max(0.0, 1.0 - n2.length_squared()))
			var g = grain.get_noise_2d(x, y)
			var normal = Vector3(n2.x + g * 0.35, n2.y + g * 0.35, z).normalized()
			var lit = max(normal.dot(light), 0.0)

			var shade = 0.18 + 1.0 * lit
			for c in craters:
				var t = (p - c[0]) / c[1]
				var cd = t.length()
				if cd < 1.0:
					if cd < 0.8:
						shade *= 0.7                          # đáy hố tối
					else:
						shade *= 1.3 if t.dot(light2) < 0.0 else 0.65   # thành hố: phía hướng sáng tối, phía kia sáng
			var col = base * (shade * (1.0 + g * 0.6))
			col.a = 1.0

			if fire:
				# vết nứt phát sáng + viền nóng
				var crack = 1.0 - clampf(abs(cracks.get_noise_2d(x, y)) / 0.07, 0.0, 1.0)
				var glow = clampf(crack + pow(dist / edge, 6.0) * 0.5, 0.0, 1.0)
				col = col.lerp(Color(1.0, 0.55, 0.1), glow)
			col.a = alpha
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)

func _make_flame() -> CPUParticles2D:
	var flame = CPUParticles2D.new()
	flame.texture = Fx.soft_texture()
	flame.local_coords = false   # hạt ở lại phía sau khi thiên thạch bay đi => thành vệt đuôi
	flame.amount = 28
	flame.lifetime = 0.7
	flame.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	flame.emission_sphere_radius = radius * 0.6
	flame.direction = -Vector2(drift, speed).normalized()
	flame.spread = 18.0
	flame.gravity = Vector2.ZERO
	flame.initial_velocity_min = 40.0
	flame.initial_velocity_max = 110.0
	flame.scale_amount_min = radius / 28.0
	flame.scale_amount_max = radius / 18.0
	var ramp = Gradient.new()
	ramp.colors = PackedColorArray([Color(1.0, 0.85, 0.35, 0.9), Color(1.0, 0.35, 0.05, 0.6), Color(0.3, 0.05, 0.0, 0.0)])
	ramp.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	flame.color_ramp = ramp
	var mat = CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	flame.material = mat
	flame.show_behind_parent = true
	return flame

# ---------- Va chạm ----------

func take_damage(amount, _attacker = null):
	sprite.modulate = Color(2.2, 2.2, 2.2)   # nháy sáng khi trúng
	if fire:
		return   # thiên thạch lửa không vỡ bằng đạn
	health -= amount
	if health <= 0:
		Audio.play("chicken_die")
		_split()
		blow_up()
	else:
		Audio.play("chicken_hit")

func _on_body_entered(body):
	if body.has_method("take_damage"):
		body.take_damage()
		_split()   # thiên thạch khổng lồ đâm tàu cũng vỡ thành mảnh
		blow_up()   # đâm vào tàu thì nổ (cả thiên thạch lửa)

# Tên lửa: thiên thạch vỡ được thì chỉ bị trừ máu như đạn (để vỡ từng cấp), còn lại nổ luôn
func rocket_hit(damage):
	if splits:
		take_damage(damage)
	else:
		blow_up()

# Sinh các mảnh con tỏa ra mọi hướng. Gọi TRƯỚC blow_up() để field không thấy số còn sống về 0 giữa chừng.
func _split():
	if not splits or removed:
		return
	var child_radius = radius * child_scale
	if child_radius < min_radius:
		return
	var angle0 = randf_range(0, TAU)
	var parent = get_parent()
	for i in split_count:
		var child = Asteroid.new()
		child.radius = child_radius
		child.splits = true
		child.bounce = true
		child.entered = true
		child.split_count = split_count
		child.min_radius = min_radius
		child.child_scale = child_scale
		child.health_scale = health_scale
		var dir = Vector2.RIGHT.rotated(angle0 + TAU * i / split_count + randf_range(-0.3, 0.3))
		var v = dir * randf_range(150.0, 230.0) + velocity * 0.3
		child.speed = v.y
		child.drift = v.x
		child.position = position + dir * child_radius * 0.6
		child_spawned.emit(child)
		parent.add_child.call_deferred(child)   # đang trong callback va chạm nên phải thêm trễ

# Nổ: chớp sáng + mảnh đá (và tia lửa nếu là thiên thạch lửa), rồi biến mất.
# Tên lửa cũng gọi hàm này.
func blow_up():
	if removed:
		return
	var parent = get_parent()
	var pos = global_position
	Audio.play("rocket_explosion", 0.25)
	Fx.flash(parent, pos, radius * 2.2, Color(1.0, 0.7, 0.3) if fire else Color(1.0, 0.9, 0.7))
	Fx.debris(parent, pos, Color(0.55, 0.5, 0.45), int(radius / 2.5) + 10, 260.0, radius / 6.0)
	Fx.debris(parent, pos, Color(1.0, 0.55, 0.15), int(radius / 3.0) + 8, 320.0, radius / 14.0, true)
	_remove()

func _remove():
	if removed:
		return
	removed = true
	gone.emit()
	queue_free()
