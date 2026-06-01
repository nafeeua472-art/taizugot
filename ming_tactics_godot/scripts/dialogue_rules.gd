extends RefCounted

func current_line(dialogue: Array[Dictionary], index: int) -> Dictionary:
	if index < 0 or index >= dialogue.size():
		return {}
	return dialogue[index]

func format_line(line: Dictionary) -> String:
	return str(line.get("speaker", "")) + "：" + str(line.get("text", ""))

func next_index(current_index: int, line_count: int) -> int:
	return mini(current_index + 1, line_count)

func is_finished(index: int, line_count: int) -> bool:
	return index >= line_count
