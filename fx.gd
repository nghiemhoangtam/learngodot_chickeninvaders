class_name Fx

# Hiệu ứng nổ dùng chung (không cần node riêng): hạt mảnh vỡ + chớp sáng.
static var _soft: GradientTexture2D

static func soft_texture() -> GradientTexture2D:
	if _soft == null:
		var gradient = Gradient.new()
		gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
		_soft = GradientTexture2D.new()
		_soft.gradient = gradient
		_soft.width = 64
		_soft.height = 64
		_soft.fill = GradientTexture2D.FILL_RADIAL
		_soft.fill_from = Vector2(0.5, 0.5)
		_soft.fill_to = Vector2(1.0, 0.5)
	return _soft

# Mảnh vỡ bay tung tóe rồi mờ dần, tự xóa khi xong.
static func debris(parent: Node, pos: Vector2, color: Color, amount: int, speed: float, size: float, glow = false):
	var p = CPUParticles2D.new()
	p.one_shot = true
	p.emitting = true
	p.explosiveness = 1.0
	p.amount = amount
	p.lifetime = 0.8
	p.spread = 180.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = speed * 0.3
	p.initial_velocity_max = speed
	p.damping_min = speed * 0.4
	p.damping_max = speed * 0.8
	p.angular_velocity_min = -360.0
	p.angular_velocity_max = 360.0
	p.scale_amount_min = size * 0.4
	p.scale_amount_max = size
	var ramp = Gradient.new()
	ramp.colors = PackedColorArray([color, Color(color.r, color.g, color.b, 0.0)])
	p.color_ramp = ramp
	if glow:
		p.texture = soft_texture()
		var mat = CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		p.material = mat
	p.position = pos
	p.finished.connect(p.queue_free)
	parent.add_child(p)

# Chớp sáng nở ra rồi tắt nhanh.
static func flash(parent: Node, pos: Vector2, radius: float, color: Color):
	var s = Sprite2D.new()
	s.texture = soft_texture()
	var mat = CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	s.material = mat
	s.modulate = color
	s.position = pos
	var full = radius * 2.0 / 64.0
	s.scale = Vector2(full, full) * 0.3
	parent.add_child(s)
	var t = s.create_tween().set_parallel(true)
	t.tween_property(s, "scale", Vector2(full, full) * 1.6, 0.3).set_ease(Tween.EASE_OUT)
	t.tween_property(s, "modulate:a", 0.0, 0.3)
	t.chain().tween_callback(s.queue_free)
