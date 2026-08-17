class_name EventSystem
extends RefCounted

func process_turn() -> void:
    if Game.rng.randf() > 0.22:
        return
    var pool := Data.events
    if pool.is_empty():
        return
    var event: Dictionary = pool[Game.rng.randi_range(0,pool.size()-1)]
    apply_event(event)

func apply_event(event: Dictionary) -> void:
    var s := Game.state
    var effects: Dictionary = event.get("effects",{})
    for key in effects:
        if s.has(key):
            s[key] = s[key] + int(effects[key])
    Game.log_event("Событие: %s" % event.get("name","Неизвестное событие"))
