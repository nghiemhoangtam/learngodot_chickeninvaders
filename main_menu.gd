extends Control

func _ready():
	$Center/VBox/OnePlayer.pressed.connect(_start.bind(1))
	$Center/VBox/TwoPlayers.pressed.connect(_start.bind(2))
	$Center/VBox/Ranking.pressed.connect(func(): get_tree().change_scene_to_file("res://leaderboard.tscn"))
	$Center/VBox/Quit.pressed.connect(get_tree().quit)
	$Center/VBox/OnePlayer.grab_focus()
	var best = Scores.best()
	$Center/VBox/Best.text = "Điểm cao nhất: %d" % best if best > 0 else ""

func _start(count):
	Game.player_count = count
	get_tree().change_scene_to_file("res://main.tscn")
