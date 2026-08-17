extends Node

var technologies: Dictionary = {}
var goods: Dictionary = {}
var governments: Dictionary = {}
var laws: Dictionary = {}
var events: Array = []

func _ready() -> void:
    technologies = _load_json("res://data/technologies.json")
    goods = _load_json("res://data/goods.json")
    governments = _load_json("res://data/governments.json")
    laws = _load_json("res://data/laws.json")
    events = _load_json("res://data/events.json")

func _load_json(path: String):
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        push_error("Не найден файл данных: " + path)
        return {}
    var parsed = JSON.parse_string(file.get_as_text())
    return parsed if parsed != null else {}

func tech(id: String) -> Dictionary:
    return technologies.get(id, {})

func good(id: String) -> Dictionary:
    return goods.get(id, {})

func government(id: String) -> Dictionary:
    return governments.get(id, {})

func law(id: String) -> Dictionary:
    return laws.get(id, {})
