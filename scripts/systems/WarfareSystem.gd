class_name WarfareSystem
extends RefCounted

func process_turn() -> void:
    for id in Game.state["wars"]:
        if not Game.state["enemies"][id]["alive"]:
            Game.state["wars"].erase(id)

func attack(id: String) -> void:
    var e: Dictionary = Game.state["enemies"][id]
    if not e["alive"]:
        return
    var attack_power := float(Game.state["weapons"]) * Game.rng.randf_range(0.8,1.2)
    var defense := float(e["weapons"]) * Game.rng.randf_range(0.8,1.2)
    if attack_power > defense:
        e["weapons"] = max(0,int(e["weapons"])-3)
        e["gold"] = max(0,int(e["gold"])-15)
        Game.state["weapons"] = max(0,int(Game.state["weapons"])-1)
        Game.state["stability"] = max(0,int(Game.state["stability"])-3)
        Game.state["relations"][id] = max(0,int(Game.state["relations"][id])-20)
        Game.log_event("Победа над %s. Враг потерял ресурсы." % e["name"])
        if e["weapons"] <= 0:
            e["alive"] = false
            Game.state["territories"][id] = true
            Game.log_event("Территория врага присоединена.")
    else:
        Game.state["weapons"] = max(0,int(Game.state["weapons"])-2)
        Game.state["stability"] = max(0,int(Game.state["stability"])-6)
        Game.log_event("Поход против %s провалился." % e["name"])
