extends Area2D

@export var speed = 250.0

func _ready():
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	position.y += speed * delta   # cộng y là rơi xuống

func _on_body_entered(body):
	if body.has_method("take_damage"):
		body.take_damage()
		queue_free()
