class_name SmugglingSystem
extends RefCounted

func process_focus() -> void:
    update_market()
    if Game.state["focus"] == "smuggling" and Game.has_tech("smuggling"):
        send_caravan()
    # Honest trade slowly improves reputation; black market wears it down.
    if Game.state["focus"] == "trade":
        Game.state["reputation"] = min(100, int(Game.state["reputation"]) + 1)
    if Game.state["focus"] == "smuggling":
        Game.state["reputation"] = max(0, int(Game.state["reputation"]) - 1)

func risk() -> float:
    var r := 0.25
    if Game.has_tech("hidden_routes"): r -= 0.08
    if Game.has_tech("corruption"): r -= 0.07
    r += max(0.0, float(50 - Game.state["reputation"]) / 200.0)
    return clamp(r, 0.05, 0.55)

func send_caravan() -> void:
    var goods := Data.goods.keys()
    var id: String = goods[Game.rng.randi_range(0, goods.size()-1)]
    if Game.rng.randf() < risk():
        Game.state["reputation"] = max(0, Game.state["reputation"] - 5)
        Game.state["stability"] = max(0, Game.state["stability"] - 2)
        Game.log_event("⚠️ Караван с %s конфискован." % Data.good(id).get("name", id))
        return
    var amount := Game.rng.randi_range(1, 3)
    Game.state["goods"][id] += amount
    Game.state["reputation"] = max(0, Game.state["reputation"] - 1)
    Game.log_event("🕶️ Караван доставил %d ед. товара: %s." % [amount, Data.good(id).get("name", id)])

func sell(id: String) -> void:
    if Game.state["goods"].get(id,0) <= 0:
        Game.log_event("Товар отсутствует на складе.")
        return
    var price := int(Game.state["market"][id])
    if Game.has_tech("guilds"):
        price = int(round(price * 1.25))
    Game.state["goods"][id] -= 1
    Game.state["gold"] += price
    Game.log_event("Продана 1 ед. %s за %d золота." % [Data.good(id).get("name",id), price])

func update_market() -> void:
    for id in Data.goods:
        var base := int(Data.good(id).get("base_price", 1))
        Game.state["market"][id] = clamp(int(round(base * Game.rng.randf_range(0.55,1.9))),1,40)
