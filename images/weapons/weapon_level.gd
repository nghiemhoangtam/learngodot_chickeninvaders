class_name WeaponLevel
extends Resource

# Dữ liệu của MỘT cấp đạn. WeaponType giữ mảng 10 phần tử kiểu này.
@export var damage = 1
@export var fire_delay = 0.25
@export var angles: Array[float] = [0.0]   # mỗi góc là một viên đạn
@export var offsets: Array[float] = [0.0]  # độ lệch ngang (pixel) của từng viên, cùng thứ tự với angles
@export var pierce = false                 # true: xuyên qua gà
@export var bullet_scale = Vector2.ONE     # đạn to hơn, tia rộng hơn
@export var texture: Texture2D                # hình đạn riêng cho cấp này; để trống thì dùng hình của WeaponType
@export var tint = Color.WHITE             # đổi màu đạn ở cấp cao
@export var note = ""                      # ghi chú cho mình, ví dụ "2 tia song song"
