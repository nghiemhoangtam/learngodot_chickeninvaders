class_name ChickenType
extends Resource

@export var name = ""
@export var texture: Texture2D
@export var health = 1
@export var score = 100     # điểm cộng cho người hạ gà
@export var radius = 26.0   # bán kính vùng va chạm
@export var frames: Array[Texture2D]

# Dựng SpriteFrames từ các khung hình; null nếu loại này chưa có khung.
func build_frames() -> SpriteFrames:
	if frames.is_empty():
		return null
	var sprite_frames = SpriteFrames.new()
	sprite_frames.set_animation_speed("default", 8.0)   # 8 khung mỗi giây
	for tex in frames:
		sprite_frames.add_frame("default", tex)
	return sprite_frames
