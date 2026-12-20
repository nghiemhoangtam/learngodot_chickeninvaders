extends CharacterBody2D

@export var speed = 400.0
@export var bullet_scene: PackedScene
var cooldown = 0.0
@export var lives = 3
var invincible = false
@export var weapon: WeaponType
@export var rocket_scene: PackedScene
@export var rockets = 3

func _physics_process(delta):
	velocity = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down") * speed
	move_and_slide()

	# Giữ tàu trong màn hình, không cần tường
	global_position = global_position.clamp(Vector2.ZERO, get_viewport_rect().size)

	cooldown -= delta
	if Input.is_action_pressed("shoot") and cooldown <= 0:
		shoot()
		cooldown = 	weapon.fire_delay
	if Input.is_action_just_pressed("rocket") and rockets > 0:
		launch_rocket()

func shoot():
	Audio.play(weapon.fire_sound)
	for angle in weapon.angles:
		var bullet = bullet_scene.instantiate()
		bullet.weapon = weapon
		bullet.rotation_degrees = angle
		get_parent().add_child(bullet)
		bullet.global_position = $Muzzle.global_position

func pick_weapon(new_weapon):
	weapon = new_weapon
	print("Đổi súng: ", weapon.name)
	
func take_damage():
	if invincible:
		return

	lives -= 1
	Audio.play("player_hit")
	print("Còn ", lives, " mạng")

	if lives <= 0:
		get_tree().reload_current_scene.call_deferred()   # hết mạng: chơi lại
		return

	# Nhấp nháy và bất tử trong 1.5 giây
	invincible = true
	var tween = create_tween().set_loops(5)
	tween.tween_property(self, "modulate:a", 0.2, 0.15)
	tween.tween_property(self, "modulate:a", 1.0, 0.15)
	await tween.finished
	invincible = false
	
func launch_rocket():
	rockets -= 1
	Audio.play("rocket_launch")
	print("Còn ", rockets, " tên lửa")
	var rocket = rocket_scene.instantiate()
	get_parent().add_child(rocket)
	rocket.global_position = $Muzzle.global_position
