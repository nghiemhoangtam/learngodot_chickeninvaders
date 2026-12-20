class_name GiantAsteroidField
extends Node2D

# Node chạy GiantAsteroidWave: thả thiên thạch khổng lồ, đếm mọi mảnh (kể cả mảnh con sinh ra sau).
signal finished

var wave: GiantAsteroidWave
var alive = 0
var done = false

func setup(data: GiantAsteroidWave):
	wave = data

func _ready():
	var width = get_viewport_rect().size.x
	for i in wave.count:
		var asteroid = Asteroid.new()
		asteroid.radius = wave.radius
		asteroid.splits = true
		asteroid.bounce = true
		asteroid.min_radius = wave.min_radius
		asteroid.child_scale = wave.child_scale
		asteroid.split_count = randi_range(wave.split_count.x, wave.split_count.y)
		asteroid.health_scale = wave.health_scale * Game.level_health_scale
		asteroid.speed = wave.speed
		asteroid.drift = randf_range(-1.0, 1.0) * wave.speed * 0.8
		asteroid.position = Vector2(width * (i + 0.5) / wave.count, -wave.radius - 10)
		_track(asteroid)
		get_parent().add_child(asteroid)   # cha của field là cảnh chính => tọa độ màn hình

# Theo dõi một mảnh, kể cả các mảnh con nó sẽ sinh ra
func _track(asteroid: Asteroid):
	alive += 1
	asteroid.gone.connect(_on_asteroid_gone)
	asteroid.child_spawned.connect(_track)

func _on_asteroid_gone():
	alive -= 1
	if alive == 0 and not done:
		done = true
		finished.emit()
