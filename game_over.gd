extends CanvasLayer

@onready var restart_button = $Center/VBox/RestartButton

func _ready():
	hide()
	restart_button.pressed.connect(_on_restart_pressed)

func open(victory = false):
	$Center/VBox/Title.text = "CHIẾN THẮNG!" if victory else "GAME OVER"
	show()
	get_tree().paused = true
	# Chờ một chút mới cho nút nhận phím, để không bấm nhầm Space khi đang bắn dở
	await get_tree().create_timer(0.6).timeout   # timer mặc định vẫn chạy khi pause
	restart_button.grab_focus()

func _on_restart_pressed():
	get_tree().paused = false   # quên dòng này thì game load lại nhưng đứng im
	get_tree().reload_current_scene()
