extends Node

const POOL_SIZE := 8

var sounds := {
	"shoot_plasma": preload("res://audio/shoot_plasma.wav"),
	"shoot_spread": preload("res://audio/shoot_spread.wav"),
	"shoot_laser": preload("res://audio/shoot_laser.wav"),
	"rocket_launch": preload("res://audio/original/rocket_launch.mp3"),
	"rocket_explosion": preload("res://audio/original/rocket_explosion.mp3"),
	"chicken_hit": preload("res://audio/original/chicken_hit.mp3"),
	"chicken_cluck": preload("res://audio/original/chicken_cluck.mp3"),   # gà chết
	"pickup_drumstick": preload("res://audio/original/pickup_drumstick.mp3"),   # Giai đoạn 2
	"pickup_roast": preload("res://audio/original/pickup_roast.mp3"),   # Giai đoạn 2 (gà quay)
	"chicken_die": [
		preload("res://audio/chicken_die_1.wav"),
		preload("res://audio/chicken_die_2.wav"),
		preload("res://audio/chicken_die_3.wav"),
		preload("res://audio/chicken_die_4.wav"),
	],
	"player_hit": preload("res://audio/player_hit.wav"),
	"pickup_gift": preload("res://audio/pickup_gift.wav"),
	"pickup_coin": preload("res://audio/pickup_coin.wav"),
	"level_up": preload("res://audio/level_up.wav"),   # lên cấp đạn
}

var music_stream: AudioStreamWAV = preload("res://audio/music_loop.wav")

var players: Array[AudioStreamPlayer] = []
var music_player: AudioStreamPlayer


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS   # pause (Game Over) không cắt tiếng đang phát và nhạc nền
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		players.append(p)
	
	
	# Nhạc nền: một player riêng, lặp vô hạn
	music_player = AudioStreamPlayer.new()
	music_player.bus="Music"
	var loop_stream := music_stream.duplicate() as AudioStreamWAV   # không sửa bản gốc dùng chung
	loop_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop_stream.loop_begin = 0
	loop_stream.loop_end = loop_stream.data.size() / 2   # 16-bit mono: 2 byte mỗi mẫu
	music_player.stream = loop_stream
	music_player.volume_db = -8.0   # nhạc nằm dưới hiệu ứng
	add_child(music_player)
	play_music()


# Một tiếng có thể là 1 stream hoặc một mảng nhiều biến thể (chọn ngẫu nhiên).
# pitch_variation: mỗi lần phát đổi cao độ ngẫu nhiên trong khoảng 1 ± giá trị này.
func play(sound_name: String, pitch_variation := 0.1):
	if not sounds.has(sound_name):
		push_warning("Audio: không có tiếng '%s'" % sound_name)
		return
	var stream = sounds[sound_name]
	if stream is Array:
		stream = stream.pick_random()
	for p in players:
		if not p.playing:
			p.stream = stream
			p.pitch_scale = randf_range(1.0 - pitch_variation, 1.0 + pitch_variation)
			p.play()
			return


func play_music():
	if not music_player.playing:
		music_player.play()


func stop_music():
	music_player.stop()
