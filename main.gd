extends Node2D

@export var gift_scene: PackedScene
@export var gift_pool: WeaponPool
@export var gift_delay = 2.0   # trung bình mấy giây rơi một quà
var gift_cooldown = 5.0   # quà đầu tiên sau 5 giây
var gifts_enabled = true

@onready var player = $Player
@onready var background = $Background
@onready var level_manager = $LevelManager
@onready var hud = $HUD
@onready var game_over = $GameOver

func _ready():
	hud.setup(player)
	player.died.connect(game_over.open)

	level_manager.setup(hud, self)
	level_manager.level_started.connect(_on_level_started)
	level_manager.transition_started.connect(_on_transition_started)
	level_manager.transition_finished.connect(_on_transition_finished)
	level_manager.all_levels_finished.connect(game_over.open.bind(true))
	level_manager.start()

func _on_level_started(level, _index):
	background.modulate = level.background_tint

# Chuyển level: tàu không bắn được, quà ngừng rơi, nền cuộn nhanh
func _on_transition_started(_next_level):
	gifts_enabled = false
	player.firing_enabled = false
	background.set_fast(true)

func _on_transition_finished():
	gifts_enabled = true
	player.firing_enabled = true
	background.set_fast(false)

func _physics_process(delta):
	if not gifts_enabled:
		return
	gift_cooldown -= delta
	if gift_cooldown <= 0:
		drop_gift()
		gift_cooldown = gift_delay * randf_range(0.5, 1.5)

func drop_gift():
	var gift = gift_scene.instantiate()
	gift.weapon = gift_pool.pick()
	var width = get_viewport_rect().size.x
	gift.position = Vector2(randf_range(50, width - 50), -30)
	add_child(gift)
