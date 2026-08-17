class_name EconomySystem
extends RefCounted

func process_turn() -> void:
    var s := Game.state
    var income := 3 + s["population"] + s["cities"].size()
    if s["focus"] == "trade":
        income += 7
    if Game.has_tech("currency"):
        income = int(round(income * 1.3))
    if "open_trade" in s["laws"]:
        income += 2
    s["gold"] += income
    s["food"] += max(1, int(s["population"] / 2))
    if s["food"] < s["population"]:
        s["stability"] = max(0, s["stability"] - 8)
        s["population"] = max(1, s["population"] - 1)
        Game.log_event("Недостаток продовольствия: население и стабильность снизились.")
    if s["focus"] == "industry":
        s["weapons"] += 2 + (1 if Game.has_tech("bronze") else 0)
    if s["focus"] == "research":
        s["science"] += 15 + (5 if Game.has_tech("writing") else 0)
    s["food"] -= s["population"]
