class_name WeaponType
extends Resource

@export var name = ""
@export var bullet_texture: Texture2D
@export var gift_texture: Texture2D   # ảnh hộp quà của vũ khí này
@export var damage = 1
@export var speed = 700.0
@export var fire_delay = 0.25
@export var angles: Array[float] = [0.0]   # mỗi góc là một viên đạn
@export var fire_sound = ""   # tên tiếng bắn trong Audio
@export var pierce = false   # true: xuyên qua gà
