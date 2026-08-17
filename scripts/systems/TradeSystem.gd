class_name TradeSystem
extends RefCounted

var routes: Array = []

func establish_route(target: String) -> bool:
    if Game.state.gold < 30:
        Game.log_event("Не хватает 30 золота на торговый маршрут.")
        return false
    if target in routes:
        return false
    if int(Game.state.relations.get(target,0)) < 45:
        Game.log_event("Отношения слишком плохи для маршрута.")
        return false
    Game.state.gold -= 30
    routes.append(target)
    Game.log_event("Открыт торговый маршрут с " + target)
    return true

func process_turn() -> void:
    for target in routes:
        var relation := int(Game.state.relations.get(target,50))
        var income := 4 + int(relation / 30)
        if Game.has_tech("guilds"):
            income += 2
        Game.state.gold += income
        Game.state.reputation = min(100, Game.state.reputation + 1)

func close_route(target: String) -> void:
    if target in routes:
        routes.erase(target)
        Game.log_event("Торговый маршрут закрыт: " + target)
