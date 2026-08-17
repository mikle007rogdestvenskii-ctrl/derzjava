class_name StatisticsSystem
extends RefCounted

var history: Array = []

func snapshot() -> void:
    history.append({
        "turn":Game.state.turn,
        "gold":Game.state.gold,
        "food":Game.state.food,
        "science":Game.state.science,
        "population":Game.state.population,
        "stability":Game.state.stability,
        "reputation":Game.state.reputation,
        "territories":Game.state.territories.size()
    })
    if history.size() > 61:
        history.pop_front()

func latest(key: String) -> int:
    if history.is_empty():
        return 0
    return int(history.back().get(key,0))

func delta(key: String) -> int:
    if history.size() < 2:
        return 0
    return int(history[-1].get(key,0)) - int(history[-2].get(key,0))

func best(key: String) -> int:
    var result := -999999
    for item in history:
        result = max(result,int(item.get(key,0)))
    return result

func average(key: String) -> float:
    if history.is_empty():
        return 0.0
    var sum := 0.0
    for item in history:
        sum += float(item.get(key,0))
    return sum / history.size()

func report() -> Dictionary:
    return {
        "turns":history.size(),
        "gold_change":delta("gold"),
        "population":latest("population"),
        "territories":latest("territories"),
        "best_gold":best("gold"),
        "avg_stability":average("stability")
    }
