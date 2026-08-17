class_name NegotiationSystem
extends RefCounted

var offers: Dictionary = {}

func create_offer(target: String, kind: String, value: int) -> Dictionary:
    return {
        "from":"player",
        "to":target,
        "kind":kind,
        "value":value,
        "turn":Game.state.turn
    }

func chance(target: String, kind: String) -> float:
    var relation := float(Game.state.relations.get(target,50))
    var bonus := 0.0
    match kind:
        "trade":
            bonus = 0.12 if Game.state.focus == "trade" else 0.0
        "peace":
            bonus = 0.15 if target in Game.state.wars else 0.0
        "alliance":
            bonus = 0.10 if Game.has_tech("diplomacy") else 0.0
        "tribute":
            bonus = 0.08
    return clamp(0.15 + relation/140.0 + bonus,0.05,0.95)

func send(target: String, kind: String, value := 0) -> bool:
    var c := chance(target,kind)
    if Game.rng.randf() > c:
        Game.state.relations[target] = max(0,int(Game.state.relations[target])-3)
        Game.log_event("%s отверг предложение." % target)
        return false
    apply(target,kind,value)
    return true

func apply(target: String, kind: String, value: int) -> void:
    match kind:
        "trade":
            Game.trade.establish_route(target)
        "peace":
            Game.state.wars.erase(target)
            Game.state.relations[target] = min(100,int(Game.state.relations[target])+15)
            Game.log_event("Заключён мир с %s." % target)
        "alliance":
            Game.state.relations[target] = min(100,int(Game.state.relations[target])+20)
            Game.state.prestige += 4
            Game.log_event("Заключён союз с %s." % target)
        "tribute":
            Game.state.gold += value
            Game.state.relations[target] = max(0,int(Game.state.relations[target])-8)
            Game.log_event("%s согласился платить дань." % target)

func demand(target: String, resource: String, amount: int) -> bool:
    var relation := int(Game.state.relations.get(target,50))
    var probability := clamp(0.05 + relation/200.0 - amount/500.0,0.02,0.85)
    if Game.rng.randf() > probability:
        Game.log_event("Требование к %s отвергнуто." % target)
        return false
    if resource == "gold":
        Game.state.gold += amount
    elif resource == "food":
        Game.state.food += amount
    Game.log_event("%s уступил по требованию." % target)
    return true
