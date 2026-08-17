extends Node

const SAVE_DIR := "user://saves"
const SLOTS := 3

func _ready() -> void:
    DirAccess.make_dir_absolute(SAVE_DIR)

func save_game(slot: int = 1) -> bool:
    slot = clamp(slot, 1, SLOTS)
    var path := "%s/slot_%d.json" % [SAVE_DIR, slot]
    var file := FileAccess.open(path, FileAccess.WRITE)
    if file == null:
        return false
    file.store_string(JSON.stringify(Game.state))
    return true

func load_game(slot: int = 1) -> bool:
    slot = clamp(slot, 1, SLOTS)
    var path := "%s/slot_%d.json" % [SAVE_DIR, slot]
    if not FileAccess.file_exists(path):
        return false
    var file := FileAccess.open(path, FileAccess.READ)
    var data = JSON.parse_string(file.get_as_text())
    if data is Dictionary:
        Game.state = data
        return true
    return false

func has_save(slot: int = 1) -> bool:
    return FileAccess.file_exists("%s/slot_%d.json" % [SAVE_DIR, clamp(slot,1,SLOTS)])
