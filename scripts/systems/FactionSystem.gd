class_name FactionSystem
extends RefCounted

var factions: Dictionary = {
    "nobles": {"name":"Знать","support":55},
    "merchants": {"name":"Купцы","support":50},
    "people": {"name":"Народ","support":55},
    "army": {"name":"Армия","support":45}
}

func process_turn() -> void:
    for id in factions:
        var f: Dictionary = factions[id]
        f["support"] = clamp(int(f["support"]) + support_delta(id), 0, 100)
        if int(f["support"]) < 20:
            Game.state.stability = max(0, Game.state.stability - 2)

func support_delta(id: String) -> int:
    match id:
        "nobles":
            return 1 if Game.state.government == "monarchy" else -1
        "merchants":
            return 2 if Game.state.focus == "trade" else 0
        "people":
            return 2 if Game.state.food >= Game.state.population else -3
        "army":
            return 2 if Game.state.focus == "industry" else -1
    return 0

func influence(id: String, amount: int) -> void:
    if not factions.has(id):
        return
    factions[id]["support"] = clamp(int(factions[id]["support"]) + amount, 0, 100)
