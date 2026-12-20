class_name BossWave
extends WaveData

const BOSS_SCENE = preload("res://boss.tscn")

@export var boss_count = 1                 # một, hai hoặc ba boss
@export var health_multiplier = 1.0        # bản bền hơn: nhân máu của ChickenType
@export var phases: Array[BossPhase] = []
@export var drop_gifts = 2                 # quà đạn rơi khi mỗi boss chết
@export var drop_drumsticks = 8            # đùi gà rơi khi mỗi boss chết

func start(parent: Node) -> Node:
	var runner = WaveRunner.new()
	parent.add_child(runner)
	var width = parent.get_viewport_rect().size.x
	var lane = width / boss_count   # mỗi boss giữ một làn, lắc trong làn của mình
	for i in boss_count:
		var boss = BOSS_SCENE.instantiate()
		boss.phases = phases
		boss.health_multiplier = health_multiplier
		boss.drop_gifts = drop_gifts
		boss.drop_drumsticks = drop_drumsticks
		boss.home_x = lane * (i + 0.5)
		boss.sway = max(lane * 0.5 - 100.0, 0.0)
		boss.position = Vector2(boss.home_x, -200)
		parent.add_child(boss)
		runner.watch(boss.died)
	return runner
