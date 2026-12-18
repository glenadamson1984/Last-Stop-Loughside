extends RefCounted

const SLOT_COUNT := 4
const FORMAT_VERSION := 1

var directory := "user://saves"


func has_slot(slot: int) -> bool:
	return FileAccess.file_exists(_slot_path(slot))


func read_slot(slot: int, defaults: Dictionary) -> Dictionary:
	var config := ConfigFile.new()
	if config.load(_slot_path(slot)) != OK:
		return {}
	if config.get_value("save", "version", 0) != FORMAT_VERSION:
		return {}
	var state: Variant = config.get_value("save", "state", {})
	# A truncated file can still have a valid version header. Never open it
	# as a brand new game that could overwrite the original slot.
	if not state is Dictionary or state.is_empty():
		return {}

	var loaded := defaults.duplicate()
	for key in defaults:
		var value: Variant = state.get(key, 1 if key == "map_version" else defaults[key])
		if typeof(value) != typeof(defaults[key]):
			return {}
		loaded[key] = value
	if not is_finite(loaded.minutes) or loaded.minutes<0:
		return {}
	return loaded


func write_slot(slot: int, state: Dictionary) -> Error:
	if slot < 0 or slot >= SLOT_COUNT:
		return ERR_INVALID_PARAMETER
	var folder := ProjectSettings.globalize_path(directory)
	var result := DirAccess.make_dir_recursive_absolute(folder)
	if result != OK:
		return result

	var path := ProjectSettings.globalize_path(_slot_path(slot))
	var pending := path + ".pending"
	var config := ConfigFile.new()
	config.set_value("save", "version", FORMAT_VERSION)
	config.set_value("save", "state", state)
	result = config.save(pending)
	if result != OK:
		return result
	return DirAccess.rename_absolute(pending, path)


func fingerprint(slot: int) -> String:
	if slot<0 or slot>=SLOT_COUNT or not has_slot(slot):
		return ""
	return FileAccess.get_sha256(_slot_path(slot))


func delete_slot(slot: int, expected: String) -> Error:
	if slot<0 or slot>=SLOT_COUNT or expected.is_empty():
		return ERR_INVALID_PARAMETER
	if fingerprint(slot)!=expected:
		return ERR_BUSY
	return DirAccess.remove_absolute(ProjectSettings.globalize_path(_slot_path(slot)))


func _slot_path(slot: int) -> String:
	return directory.path_join("slot_%d.cfg" % (slot + 1))
