extends Area2D

signal died   # gà vừa chết (Flock dùng để đếm gà còn sống)

@export var type: ChickenType
@export var drumstick_scene: PackedScene
@export var drumstick_texture: Texture2D
@export var roast_texture: Texture2D
@export_range(0.0, 1.0) var drumstick_chance = 0.35
@export_range(0.0, 1.0) var roast_chance = 0.02
var health = 1
var time = 0.0
var phase =0.0

func _ready():
	health = type.health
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
	
func _process(delta):
		time += delta
		var sprite = $AnimatedSprite2D

		# Chỉ còn nhấp nhô nhẹ và nghiêng, phần vỗ cánh đã do khung hình đảm nhận
		sprite.position.y = sin(time * 3.0 + phase) * 4.0
		sprite.rotation = sin(time * 4.0 + phase) * 0.05

func take_damage(amount):
	if health <= 0:
		return   # đã chết rồi, bỏ qua

	health -= amount
	if health <= 0:
		Audio.play("chicken_cluck", 0.15)
		drop_loot()
		died.emit()
		queue_free()
	else:
		Audio.play("chicken_hit")
		modulate = Color(1, 0.4, 0.4)
		create_tween().tween_property(self, "modulate", Color.WHITE, 0.15)


func drop_loot():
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
