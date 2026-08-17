class_name DiplomacySystem
extends RefCounted

func process_turn() -> void:
    for id in Game.state["relations"]:
        var v: int = Game.state["relations"][id]
        v += Game.rng.randi_range(-2,2)
        Game.state["relations"][id] = clamp(v,0,100)

func improve(id: String) -> void:
    if Game.state["gold"] < 10:
        Game.log_event("Нужно 10 золота.")
        return
    Game.state["gold"] -= 10
    Game.state["relations"][id] = clamp(Game.state["relations"][id] + 10,0,100)
    Game.log_event("Отношения улучшены.")

func trade(id: String) -> void:
    if Game.state["relations"][id] < 35:
        Game.log_event("Отношения слишком плохие для торгового соглашения.")
        return
    Game.state["gold"] += 10
    Game.state["relations"][id] = clamp(Game.state["relations"][id] + 2,0,100)
    Game.log_event("Торговое соглашение принесло 10 золота.")
