class_name AISystem
extends RefCounted

func process_turn() -> void:
    for id in Game.state["enemies"]:
        var e: Dictionary = Game.state["enemies"][id]
        if not e["alive"]:
            continue
        e["gold"] += 4
        if Game.rng.randf() < 0.65:
            e["weapons"] += 1
        if Game.rng.randf() < 0.10 and int(e["weapons"]) > int(Game.state["weapons"]) + 2:
            Game.state["weapons"] = max(0,int(Game.state["weapons"])-1)
            Game.state["stability"] = max(0,int(Game.state["stability"])-4)
            Game.log_event("%s совершила рейд." % e["name"])
