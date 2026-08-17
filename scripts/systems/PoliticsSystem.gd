class_name PoliticsSystem
extends RefCounted

var pressure: Dictionary = {
    "nobles": 0,
    "merchants": 0,
    "people": 0,
    "army": 0
}

func process_turn() -> void:
    update_pressure()
    apply_government()
    check_crisis()

func update_pressure() -> void:
    pressure["nobles"] = clamp(int(Game.state.stability) - 40, -40, 40)
    pressure["merchants"] = int(Game.state.reputation) - 50
    pressure["people"] = int(Game.state.food) - int(Game.state.population)
    pressure["army"] = int(Game.state.weapons) - int(Game.state.population / 2)

func apply_government() -> void:
    match Game.state.government:
        "monarchy":
            Game.state.stability += 1
        "republic":
            Game.state.reputation += 1
        "merchant_republic":
            Game.state.gold += 3
        "military_state":
            Game.state.weapons += 1
            Game.state.reputation = max(0, Game.state.reputation - 1)

func check_crisis() -> void:
    if Game.state.stability < 20 and Game.rng.randf() < 0.18:
        Game.log_event("Политический кризис: элиты требуют уступок.")
        Game.state.gold = max(0, Game.state.gold - 12)
        Game.state.stability = max(0, Game.state.stability - 2)

func enact(id: String) -> bool:
    var law := Data.law(id)
    if law.is_empty() or id in Game.state.laws:
        return false
    var cost := int(law.get("cost", 0))
    if Game.state.gold < cost:
        return false
    Game.state.gold -= cost
    Game.state.laws.append(id)
    Game.log_event("Принят закон: " + str(law.get("name", id)))
    return true
