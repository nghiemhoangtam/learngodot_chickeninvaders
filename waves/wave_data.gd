class_name WaveData
extends Resource

# Lớp cha của mọi loại wave. Resource chỉ giữ cấu hình;
# trạng thái đang chạy nằm trong node do start() tạo ra.
@export var title = ""   # tên hiện cùng "Wave N" (để trống thì chỉ hiện số)

# Tạo node chạy wave, thêm vào `parent`, trả về node đó.
# Node trả về phải có signal `finished` (phát đúng một lần khi wave kết thúc).
func start(_parent: Node) -> Node:
	push_error("WaveData.start() chưa được lớp con cài đặt")
	return null
