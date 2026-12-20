extends Node

# Autoload `Scores`: lưu danh sách điểm vào user://scores.json (điểm + ngày).
const PATH = "user://scores.json"
const MAX_ENTRIES = 50

var entries: Array = []   # [{score: int, date: String}], điểm cao trước

func _ready():
	load_scores()

func load_scores():
	entries = []
	if not FileAccess.file_exists(PATH):
		return
	var file = FileAccess.open(PATH, FileAccess.READ)
	if file == null:
		return
	var data = JSON.parse_string(file.get_as_text())
	if data is Array:   # file hỏng hoặc sai dạng thì bỏ qua, coi như chưa có
		for item in data:
			if item is Dictionary and item.has("score"):
				entries.append({"score": int(item["score"]), "date": str(item.get("date", ""))})
	entries.sort_custom(func(a, b): return a["score"] > b["score"])

func best() -> int:
	return entries[0]["score"] if not entries.is_empty() else 0

# Thêm điểm mới; trả về true nếu phá kỷ lục cũ (so sánh TRƯỚC khi thêm).
func submit(score: int) -> bool:
	if score <= 0:
		return false
	var is_record = score > best()
	entries.append({"score": score, "date": Time.get_date_string_from_system()})
	entries.sort_custom(func(a, b): return a["score"] > b["score"])
	if entries.size() > MAX_ENTRIES:
		entries.resize(MAX_ENTRIES)
	var file = FileAccess.open(PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(entries))
	return is_record
