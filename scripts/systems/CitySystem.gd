class_name CitySystem
extends RefCounted

func process_turn() -> void:
    var s := Game.state
    for city in s["cities"]:
        if city["focus"] == "food" and s["food"] >= 4:
            city["population"] += 1
            s["population"] += 1
            s["food"] -= 2

func found_city() -> bool:
    var s := Game.state
    if s["gold"] < 80:
        Game.log_event("Основание города стоит 80 золота.")
        return false
    s["gold"] -= 80
    var n := s["cities"].size() + 1
    var id := "city_%d" % n
    s["cities"].append({"id":id,"name":"Город %d" % n,"population":2,"focus":"food","level":1})
    s["territories"][id] = true
    Game.log_event("Основан новый город.")
    return true
