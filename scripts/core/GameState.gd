class_name GameState
extends RefCounted

var data: Dictionary = {}

func from_game(source: Dictionary) -> void:
    data = source.duplicate(true)

func get_int(key: String, fallback := 0) -> int:
    return int(data.get(key, fallback))

func add(key: String, amount: int) -> void:
    data[key] = get_int(key) + amount

func clamp_value(key: String, low: int, high: int) -> void:
    data[key] = clamp(get_int(key), low, high)

func has(key: String) -> bool:
    return data.has(key)
