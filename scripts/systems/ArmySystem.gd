class_name ArmySystem
extends RefCounted

var doctrines := {
    "defensive":{"name":"Оборона","attack":0.85,"defense":1.30,"upkeep":1.0},
    "balanced":{"name":"Сбалансированная","attack":1.00,"defense":1.00,"upkeep":1.0},
    "aggressive":{"name":"Агрессивная","attack":1.25,"defense":0.85,"upkeep":1.20},
    "raiding":{"name":"Налёты","attack":1.10,"defense":0.75,"upkeep":0.95}
}
var doctrine := "balanced"

func set_doctrine(id: String) -> bool:
    if not doctrines.has(id):
        return false
    doctrine = id
    Game.log_event("Военная доктрина: " + str(doctrines[id].name))
    return true

func attack_power() -> int:
    var base := int(Game.state.weapons)
    if Game.has_tech("steel"):
        base += int(Game.state.population / 3)
    return int(round(base * float(doctrines[doctrine].attack)))

func defense_power() -> int:
    var base := int(Game.state.weapons)
    return int(round(base * float(doctrines[doctrine].defense)))

func upkeep() -> int:
    return max(1,int(round(Game.state.population / 3.0 * float(doctrines[doctrine].upkeep))))

func process_turn() -> void:
    var cost := upkeep()
    if Game.state.gold >= cost:
        Game.state.gold -= cost
    else:
        Game.state.stability = max(0,Game.state.stability-3)
        Game.log_event("Армия недополучила жалование.")

func garrison(city_id: String, amount: int) -> bool:
    for city in Game.state.cities:
        if city.id == city_id:
            if Game.state.weapons < amount:
                return false
            city["garrison"] = int(city.get("garrison",0)) + amount
            Game.state.weapons -= amount
            return true
    return false

func mobilize(city_id: String) -> int:
    for city in Game.state.cities:
        if city.id == city_id:
            var value := min(int(city.get("garrison",0)),3)
            city["garrison"] = int(city.get("garrison",0)) - value
            Game.state.weapons += value
            return value
    return 0
