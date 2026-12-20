extends Node2D

@export var gift_scene: PackedScene
@export var gift_weapons: Array[WeaponType]
@export var gift_delay = 2.0   # trung bình mấy giây rơi một quà
var gift_cooldown = 5.0   # quà đầu tiên sau 5 giây

@onready var player = $Player
@onready var flock = $Flock
@onready var hud = $HUD
@onready var game_over = $GameOver

func _ready():
	hud.setup(player)
	player.died.connect(game_over.open)
	flock.finished.connect(_on_wave_finished)

# Tạm thời: hết gà thì báo rồi sinh lại đàn giống cũ (Giai đoạn 4 thay bằng wave tiếp theo)
func _on_wave_finished():
	await hud.show_message("Wave hoàn thành!", 2.5)
	flock.spawn()

func _physics_process(delta):
	gift_cooldown -= delta
	if gift_cooldown <= 0:
		drop_gift()
		gift_cooldown = gift_delay * randf_range(0.5, 1.5)

func drop_gift():
	var gift = gift_scene.instantiate()
	gift.weapon = gift_weapons.pick_random()
	var width = get_viewport_rect().size.x
	gift.position = Vector2(randf_range(50, width - 50), -30)
	add_child(gift)
