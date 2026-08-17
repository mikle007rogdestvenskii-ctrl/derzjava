class_name ProvinceSystem
extends RefCounted

var provinces: Dictionary = {}
var selected := ""

func load_world() -> void:
    provinces = Data._load_json("res://data/provinces.json")

func select(id: String) -> void:
    if provinces.has(id):
        selected = id

func income(id: String) -> int:
    if not provinces.has(id):
        return 0
    var p: Dictionary = provinces[id]
    var value := int(p.get("income",1))
    if p.get("terrain","") == "river":
        value += 2
    if p.get("terrain","") == "mountain" and Game.has_tech("mining"):
        value += 3
    return value

func conquer(id: String) -> bool:
    if not provinces.has(id):
        return false
    var p: Dictionary = provinces[id]
    if p.get("owner","neutral") == "player":
        return false
    var cost := int(p.get("defense",2))
    if Game.state.weapons < cost:
        Game.log_event("Недостаточно оружия для захвата провинции.")
        return false
    Game.state.weapons -= max(1,cost/2)
    p["owner"] = "player"
    Game.state.territories[id] = true
    Game.state.stability = max(0, Game.state.stability - 4)
    Game.log_event("Провинция захвачена: " + str(p.get("name",id)))
    return true

func process_turn() -> void:
    for id in Game.state.territories:
        if provinces.has(id):
            Game.state.gold += income(id)
