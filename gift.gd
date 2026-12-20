extends Area2D

@export var speed = 150.0
var weapon: WeaponType

func _ready():
	$Icon.texture = weapon.bullet_texture
	if weapon.gift_texture:
		$Box.texture = weapon.gift_texture
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	position.y += speed * delta

func _on_body_entered(body):
	if body.has_method("pick_weapon"):
		body.pick_weapon(weapon)
		Audio.play("pickup_gift")
		queue_free()
