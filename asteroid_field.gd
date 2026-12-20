class_name AsteroidField
extends Node2D

# Node chạy AsteroidWave: thả thiên thạch theo nhịp, hết khi thả đủ và cục cuối đã biến mất.
signal finished

var wave: AsteroidWave
var to_spawn = 0
var alive = 0
var cooldown = 1.0
var done = false

func setup(data: AsteroidWave):
	wave = data
	to_spawn = data.count

func _physics_process(delta):
	if to_spawn <= 0:
		return
	cooldown -= delta
	if cooldown <= 0:
		_spawn()
		cooldown = wave.interval * randf_range(0.5, 1.5)

func _spawn():
	to_spawn -= 1
	var asteroid = Asteroid.new()
	asteroid.fire = randf() < wave.fire_chance
	asteroid.radius = randf_range(wave.radius_range.x, wave.radius_range.y)
	asteroid.speed = randf_range(wave.speed_range.x, wave.speed_range.y)
	var width = get_viewport_rect().size.x
	var dir = wave.direction
	if dir == AsteroidWave.Direction.MIXED:
		dir = [AsteroidWave.Direction.DOWN, AsteroidWave.Direction.LEFT, AsteroidWave.Direction.RIGHT].pick_random()
	match dir:
		AsteroidWave.Direction.LEFT:
			# chéo sang trái: xuất hiện từ trên, lệch về phía phải để còn kịp trôi qua màn hình
			asteroid.position = Vector2(randf_range(width * 0.3, width + 60), -asteroid.radius - 10)
			asteroid.drift = -asteroid.speed * randf_range(0.5, 0.9)
		AsteroidWave.Direction.RIGHT:
			asteroid.position = Vector2(randf_range(-60, width * 0.7), -asteroid.radius - 10)
			asteroid.drift = asteroid.speed * randf_range(0.5, 0.9)
		_:
			asteroid.position = Vector2(randf_range(40, width - 40), -asteroid.radius - 10)
			asteroid.drift = randf_range(-60, 60)   # trôi hơi lệch cho đỡ đơn điệu
	asteroid.gone.connect(_on_asteroid_gone)
	alive += 1
	# thêm vào cha của field (cảnh chính) cho tọa độ là tọa độ màn hình
	get_parent().add_child(asteroid)

func _on_asteroid_gone():
	alive -= 1
	if to_spawn <= 0 and alive == 0 and not done:
		done = true
		finished.emit()
