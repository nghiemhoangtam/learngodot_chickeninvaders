extends Node2D

@export var gift_scene: PackedScene
@export var gift_pool: WeaponPool
const GIFTS_PER_WAVE = Vector2i(0, 2)    # mỗi wave rơi ngẫu nhiên từ 0 đến 2 quà (nhân với số người chơi)
const GIFT_TIME_RANGE = Vector2(2.0, 12.0)   # quà rơi sau bao nhiêu giây kể từ đầu wave
const LIFE_EVERY_WAVES = 2    # qua mỗi 2 wave thì mỗi người còn sống được +1 mạng
var waves_cleared = 0
var gifts_enabled = true

const PLAYER_SCENE = preload("res://player.tscn")
const SHIP2 = preload("res://images/ship2.svg")
const NO_HIT_BONUS = 1000   # thưởng khi không mất mạng trong wave

var players: Array = []
@onready var background = $Background
@onready var level_manager = $LevelManager
@onready var hud = $HUD
@onready var game_over = $GameOver

func _ready():
	_spawn_players()

	level_manager.setup(hud, self)
	level_manager.level_started.connect(_on_level_started)
	level_manager.transition_started.connect(_on_transition_started)
	level_manager.transition_finished.connect(_on_transition_finished)
	level_manager.wave_started.connect(_on_wave_started)
	level_manager.wave_cleared.connect(_on_wave_cleared)
	level_manager.all_levels_finished.connect(_finish_game.bind(true))
	level_manager.start()

func _enter_tree():
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN   # người 1 dùng chuột: ẩn con trỏ mặc định

func _exit_tree():
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _spawn_players():
	var size = get_viewport_rect().size
	var count = Game.player_count
	for i in count:
		var p = PLAYER_SCENE.instantiate()
		p.player_id = i + 1
		# người 1 dùng chuột, người 2 dùng bàn phím
		p.control = Player.Scheme.MOUSE if i == 0 else Player.Scheme.KEYBOARD
		if i == 1:
			p.ship_texture = SHIP2
		var x = size.x / 2.0 if count == 1 else size.x * (0.35 + 0.3 * i)
		p.position = Vector2(x, size.y - 80)
		add_child(p)
		p.died.connect(_on_player_died.bind(p))
		hud.add_player(p)
		players.append(p)

func _on_player_died(p):
	hud.player_out(p)
	for other in players:
		if other.lives > 0:
			return   # còn người chơi tiếp
	_finish_game(false)

func _finish_game(victory):
	game_over.open(victory, players)

func _on_wave_started(_wave):
	for p in players:
		p.hit_this_wave = false
	for i in randi_range(GIFTS_PER_WAVE.x, GIFTS_PER_WAVE.y * Game.player_count):
		_drop_gift_later(randf_range(GIFT_TIME_RANGE.x, GIFT_TIME_RANGE.y))

func _drop_gift_later(delay):
	await get_tree().create_timer(delay, false).timeout
	if gifts_enabled:
		drop_gift()

func _on_wave_cleared(_wave):
	waves_cleared += 1
	if waves_cleared % LIFE_EVERY_WAVES == 0:
		for p in players:
			if p.lives > 0:
				p.add_life()
	for p in players:
		if p.lives > 0 and not p.hit_this_wave:
			p.add_score(NO_HIT_BONUS)

func _on_level_started(level, index):
	background.modulate = level.background_tint
	Game.level_health_scale = level.health_scale

# Chuyển level: tàu không bắn được, quà ngừng rơi, nền cuộn nhanh
func _on_transition_started(_next_level):
	gifts_enabled = false
	for p in players:
		p.firing_enabled = false
	background.set_fast(true)

func _on_transition_finished():
	gifts_enabled = true
	for p in players:
		p.firing_enabled = true
	background.set_fast(false)

func drop_gift():
	var gift = gift_scene.instantiate()
	gift.weapon = gift_pool.pick()
	var width = get_viewport_rect().size.x
	gift.position = Vector2(randf_range(50, width - 50), -30)
	add_child(gift)
