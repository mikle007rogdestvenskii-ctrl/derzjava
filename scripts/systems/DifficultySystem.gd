class_name DifficultySystem
extends RefCounted

var modes := {
    "easy":{"income":1.20,"food":1.15,"ai":0.80,"event":0.80},
    "normal":{"income":1.00,"food":1.00,"ai":1.00,"event":1.00},
    "hard":{"income":0.90,"food":0.90,"ai":1.25,"event":1.20},
    "legendary":{"income":0.80,"food":0.80,"ai":1.50,"event":1.40}
}

func multiplier(key: String) -> float:
    var mode: String = Game.state.get("difficulty","normal")
    return float(modes.get(mode,modes["normal"]).get(key,1.0))

func set_mode(mode: String) -> bool:
    if not modes.has(mode):
        return false
    if Game.state.turn > 1:
        return false
    Game.state.difficulty = mode
    Game.log_event("Сложность установлена: " + mode)
    return true

func ai_gold(value: int) -> int:
    return int(round(value * multiplier("ai")))

func player_income(value: int) -> int:
    return int(round(value * multiplier("income")))

func event_probability(value: float) -> float:
    return clamp(value * multiplier("event"),0.0,1.0)

func food_output(value: int) -> int:
    return max(0,int(round(value * multiplier("food"))))
