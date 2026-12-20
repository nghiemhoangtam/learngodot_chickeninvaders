class_name BossPhase
extends Resource

enum Attack {
	FAN,     # xòe một chùm trứng hình quạt đi xuống
	AIMED,   # bắn thẳng về phía tàu
	# số 2 từng là RAIN (đã bỏ); giữ nguyên số của SPRAY/SUMMON để khỏi hỏng các file level
	SPRAY = 3,   # boss phun liên tục trứng theo các hướng ngẫu nhiên trong hình quạt
	SUMMON = 4,  # triệu hồi gà con lao về phía tàu (shots = số con mỗi lần)
}

# Pha này có hiệu lực khi máu còn lại <= health_threshold (tỉ lệ 0..1).
# Pha đầu nên để 1.0. Xếp các pha theo ngưỡng giảm dần.
@export_range(0.0, 1.0) var health_threshold = 1.0
@export var move_speed = 1.0         # tốc độ lắc ngang (rad/giây của sin)
@export var attack_delay = 1.8       # giây giữa hai đợt tấn công
@export var attack: Attack = Attack.FAN
@export var shots = 5                # số trứng mỗi đợt
@export var spread_degrees = 60.0    # độ xòe của FAN
@export var projectile_speed = 260.0

# Chỉ dùng cho SUMMON
@export var summon_type: ChickenType        # loại gà được triệu hồi (để trống: gà con)
@export var max_minions = 6                 # tối đa bấy nhiêu con còn sống cùng lúc của mỗi boss; đầy thì boss bắn nhắm tàu thay
